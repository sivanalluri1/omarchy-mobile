// SPDX-License-Identifier: GPL-2.0-only
/*
 * Adds the camera hardware of SM-P613 to the device tree of a running kernel.
 *
 * The nodes come from a compiled overlay (gta4xlve-camera.dtbo). Only new nodes
 * are supported; properties of existing nodes are never changed. They stay until
 * the next start.
 *
 * The camera I/O supply is ldo18 of the PM6150. The base device tree allows 2.5
 * to 3.3 V for it, the stock one sets 1.8 V. Nothing is added unless the supply
 * is unused and could be set to 1.8 V.
 *
 * The clock driver of kernel #8 has no reset lines, so this module also offers
 * the one the camera needs, the reset of the camera NoC.
 */
#include <linux/delay.h>
#include <linux/device.h>
#include <linux/firmware.h>
#include <linux/io.h>
#include <linux/libfdt.h>
#include <linux/module.h>
#include <linux/of.h>
#include <linux/of_fdt.h>
#include <linux/of_platform.h>
#include <linux/platform_device.h>
#include <linux/regulator/driver.h>
#include <linux/regulator/machine.h>
#include <linux/reset-controller.h>
#include <linux/slab.h>

#define IO_UV 1800000
#define CAM_CC_CAMNOC_BCR 0x0ad0b120

static char *overlay = "gta4xlve-camera.dtbo";
module_param(overlay, charp, 0444);

static struct of_changeset cs;
static void __iomem *noc_bcr;

static int noc_reset(struct reset_controller_dev *rcdev, unsigned long id)
{
	u32 v = readl(noc_bcr);

	writel(v | BIT(0), noc_bcr);
	readl(noc_bcr);
	udelay(50);
	writel(v & ~BIT(0), noc_bcr);
	readl(noc_bcr);
	udelay(50);
	return 0;
}

static int noc_xlate(struct reset_controller_dev *rcdev, const struct of_phandle_args *args)
{
	return 0;
}

static const struct reset_control_ops noc_reset_ops = { .reset = noc_reset };
static struct reset_controller_dev noc_rcdev = {
	.ops = &noc_reset_ops,
	.owner = THIS_MODULE,
	.nr_resets = 1,
	.of_xlate = noc_xlate,
};

static int noc_reset_probe(struct platform_device *pdev)
{
	noc_bcr = devm_ioremap(&pdev->dev, CAM_CC_CAMNOC_BCR, 4);
	if (!noc_bcr)
		return -ENOMEM;
	noc_rcdev.dev = &pdev->dev;
	noc_rcdev.of_node = pdev->dev.of_node;
	return devm_reset_controller_register(&pdev->dev, &noc_rcdev);
}

static const struct of_device_id noc_reset_match[] = {
	{ .compatible = "samsung,gta4xlve-camnoc-reset" },
	{ }
};

static struct platform_driver noc_reset_driver = {
	.probe = noc_reset_probe,
	.driver = {
		.name = "gta4xlve-camnoc-reset",
		.of_match_table = noc_reset_match,
		.suppress_bind_attrs = true,
	},
};

static struct property *find_prop(const struct device_node *np, const char *name)
{
	struct property *p;

	for (p = np->properties; p; p = p->next)
		if (!strcmp(p->name, name))
			return p;
	return NULL;
}

static struct device_node *find_child(const struct device_node *np,
				      const char *name, size_t len)
{
	struct device_node *c;

	for (c = np->child; c; c = c->sibling) {
		const char *n = kbasename(c->full_name);

		if (strlen(n) == len && !strncmp(n, name, len))
			return c;
	}
	return NULL;
}

static struct device_node *walk(struct device_node *np, const char *path)
{
	while (np && *path == '/') {
		size_t len = strcspn(++path, "/:");

		if (!len)
			break;
		np = find_child(np, path, len);
		path += len;
	}
	return np;
}

static void shift_phandles(struct device_node *np, u32 delta)
{
	struct property *p = find_prop(np, "phandle");
	struct device_node *c;

	if (p && p->length == 4)
		be32_add_cpu(p->value, delta);
	for (c = np->child; c; c = c->sibling)
		shift_phandles(c, delta);
}

static int shift_local(struct device_node *fix, struct device_node *np, u32 delta)
{
	struct device_node *c, *t;
	struct property *f, *p;
	int i, ret;

	for (f = fix->properties; f; f = f->next) {
		if (!strcmp(f->name, "name"))
			continue;
		p = find_prop(np, f->name);
		if (!p)
			return -EINVAL;
		for (i = 0; i + 4 <= f->length; i += 4) {
			u32 off = be32_to_cpup(f->value + i);

			if (off + 4 > p->length)
				return -EINVAL;
			be32_add_cpu(p->value + off, delta);
		}
	}
	for (c = fix->child; c; c = c->sibling) {
		const char *n = kbasename(c->full_name);

		t = find_child(np, n, strlen(n));
		ret = t ? shift_local(c, t, delta) : -EINVAL;
		if (ret)
			return ret;
	}
	return 0;
}

static int resolve_external(struct device_node *root, struct device_node *fix)
{
	struct device_node *sym __free(device_node) = of_find_node_by_path("/__symbols__");
	struct property *f, *p;

	if (!sym)
		return -ENOENT;
	for (f = fix->properties; f; f = f->next) {
		struct device_node *ref __free(device_node) = NULL;
		const char *path, *s;

		if (!strcmp(f->name, "name"))
			continue;
		if (of_property_read_string(sym, f->name, &path) ||
		    !(ref = of_find_node_by_path(path)) || !ref->phandle) {
			pr_err("camera: label %s not found\n", f->name);
			return -ENOENT;
		}
		for (s = f->value; s < (char *)f->value + f->length; s += strlen(s) + 1) {
			const char *prop = strchr(s, ':'), *off;
			struct device_node *np = walk(root, s);
			char name[32];
			u32 o;

			off = prop ? strchr(prop + 1, ':') : NULL;
			if (!np || !off || off - prop > sizeof(name) || kstrtou32(off + 1, 10, &o))
				return -EINVAL;
			strscpy(name, prop + 1, off - prop);
			p = find_prop(np, name);
			if (!p || o + 4 > p->length)
				return -EINVAL;
			*(__be32 *)(p->value + o) = cpu_to_be32(ref->phandle);
		}
	}
	return 0;
}

/* A node takes its properties along, as attaching reads its phandle from them. */
static int copy_props(struct device_node *to, const struct device_node *from)
{
	struct property *p, *n, **tail = &to->properties;

	for (p = from->properties; p; p = p->next) {
		if (!strcmp(p->name, "name"))
			continue;
		n = kzalloc(sizeof(*n), GFP_KERNEL);
		if (!n)
			return -ENOMEM;
		n->name = kstrdup(p->name, GFP_KERNEL);
		n->value = kmemdup(p->value, max(p->length, 1), GFP_KERNEL);
		n->length = p->length;
		of_property_set_flag(n, OF_DYNAMIC);
		*tail = n;
		tail = &n->next;
		if (!n->name || !n->value)
			return -ENOMEM;
	}
	return 0;
}

static int add_children(struct device_node *parent, const struct device_node *from)
{
	struct device_node *c, *np, *old;
	int ret;

	for (c = from->child; c; c = c->sibling) {
		const char *n = kbasename(c->full_name);

		old = find_child(parent, n, strlen(n));
		if (old) {
			pr_err("camera: %pOF exists already\n", old);
			return -EEXIST;
		}
		np = of_changeset_create_node(&cs, parent, n);
		if (!np)
			return -ENOMEM;
		/* Pin settings never become a device; nobody may wait for one. */
		if (find_prop(c, "pins"))
			fwnode_set_flag(&np->fwnode, FWNODE_FLAG_NOT_DEVICE);
		ret = copy_props(np, c) ?: add_children(np, c);
		if (ret)
			return ret;
	}
	return 0;
}

static int match_io(struct device *dev, const void *np)
{
	return dev->of_node == np && dev->class && !strcmp(dev->class->name, "regulator");
}

static int set_io_voltage(void)
{
	struct device_node *np __free(device_node) =
		of_find_node_by_path("/soc@0/rsc@18200000/regulators-0/ldo18");
	struct platform_device *pdev;
	struct regulator_dev *rdev;
	struct device *dev;
	int sel, uv, ret = -EBUSY;

	if (!np)
		return -ENOENT;
	pdev = of_find_device_by_node(np->parent);
	if (!pdev)
		return -EPROBE_DEFER;
	dev = device_find_child(&pdev->dev, np, match_io);
	put_device(&pdev->dev);
	if (!dev)
		return -EPROBE_DEFER;

	rdev = container_of(dev, struct regulator_dev, dev);
	if (rdev->use_count || rdev->open_count) {
		pr_err("camera: ldo18 is in use\n");
		goto put;
	}
	sel = regulator_map_voltage_linear_range(rdev, IO_UV, IO_UV);
	if (sel < 0) {
		ret = sel;
		goto put;
	}
	rdev->constraints->min_uV = IO_UV;
	rdev->constraints->max_uV = IO_UV;
	ret = rdev->desc->ops->set_voltage_sel(rdev, sel);
	uv = regulator_list_voltage_linear_range(rdev, rdev->desc->ops->get_voltage_sel(rdev));
	if (!ret && uv != IO_UV)
		ret = -ERANGE;
	pr_info("camera: I/O supply %d uV (%d)\n", uv, ret);
put:
	put_device(dev);
	return ret;
}

static int __init camera_nodes_init(void)
{
	struct device_node *root = NULL, *fix, *frag, *np;
	const struct firmware *fw;
	void *mem, *blob;
	u32 max = 0;
	int ret;

	if (!of_machine_is_compatible("samsung,gta4xlve"))
		return -ENODEV;
	ret = request_firmware(&fw, overlay, NULL);
	if (ret)
		return ret;
	/* The unflattened tree points into the blob, so both are kept. */
	blob = kmemdup(fw->data, fw->size, GFP_KERNEL);
	ret = !blob ? -ENOMEM : fw->size < sizeof(struct fdt_header) ||
	      fdt_magic(blob) != FDT_MAGIC || fdt_totalsize(blob) > fw->size ? -EINVAL : 0;
	release_firmware(fw);
	if (ret)
		goto free;
	mem = of_fdt_unflatten_tree(blob, NULL, &root);
	if (!mem || !root) {
		ret = -EINVAL;
		goto free;
	}

	for (np = of_find_all_nodes(NULL); np; np = of_find_all_nodes(np))
		if (np->phandle != 0xffffffff)
			max = max(max, np->phandle);
	shift_phandles(root, max + 1);
	fix = find_child(root, "__local_fixups__", 16);
	ret = fix ? shift_local(fix, root, max + 1) : 0;
	fix = find_child(root, "__fixups__", 10);
	if (!ret && fix)
		ret = resolve_external(root, fix);
	if (ret)
		goto free_tree;

	of_changeset_init(&cs);
	for (frag = root->child; frag && !ret; frag = frag->sibling) {
		struct device_node *target, *body = find_child(frag, "__overlay__", 11);
		struct property *t = find_prop(frag, "target"), *tp = find_prop(frag, "target-path"), *p;

		if (!body)
			continue;
		for (p = body->properties; p; p = p->next)
			if (strcmp(p->name, "name")) {
				pr_err("camera: overlay changes an existing node\n");
				ret = -EINVAL;
			}
		if (ret)
			break;
		target = t ? of_find_node_by_phandle(be32_to_cpup(t->value)) :
			 tp ? of_find_node_by_path(tp->value) : NULL;
		/* The reference on the target is kept, as the new nodes stay. */
		ret = target ? add_children(target, body) : -ENOENT;
	}
	ret = ret ?: set_io_voltage();
	ret = ret ?: platform_driver_register(&noc_reset_driver);
	if (!ret) {
		ret = of_changeset_apply(&cs);
		if (!ret)
			return 0;
		platform_driver_unregister(&noc_reset_driver);
	}
	of_changeset_destroy(&cs);
free_tree:
	kfree(mem);
free:
	kfree(blob);
	return ret;
}
module_init(camera_nodes_init);
MODULE_FIRMWARE("gta4xlve-camera.dtbo");
MODULE_DESCRIPTION("Camera nodes for SM-P613");
MODULE_LICENSE("GPL");
