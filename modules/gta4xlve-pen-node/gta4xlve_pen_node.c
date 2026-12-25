// SPDX-License-Identifier: GPL-2.0-only
/* Describes the S Pen digitizer of SM-P613 to a running kernel. */
#include <linux/module.h>
#include <linux/of.h>

static unsigned int addr = 0x56;
module_param(addr, uint, 0444);
static struct of_changeset cs;

static int __init pen_init(void)
{
	struct device_node *bus, *tlmm, *vdd, *np;
	u32 irq[3], fwe[3];
	char name[24];
	int ret = -ENODEV;

	if (!of_machine_is_compatible("samsung,gta4xlve"))
		return -ENODEV;
	bus = of_find_node_by_path("/soc@0/geniqup@ac0000/i2c@a84000");
	tlmm = of_find_node_by_path("/soc@0/pinctrl@3500000");
	vdd = of_find_node_by_path("/soc@0/rsc@18200000/regulators-1/ldo7");
	if (!bus || !tlmm || !vdd || !tlmm->phandle || !vdd->phandle)
		goto put;

	of_changeset_init(&cs);
	snprintf(name, sizeof(name), "digitizer@%x", addr);
	np = of_changeset_create_node(&cs, bus, name);
	if (!np) {
		ret = -ENOMEM;
		goto destroy;
	}
	irq[0] = fwe[0] = tlmm->phandle;
	irq[1] = 66; irq[2] = 8; /* level low */
	fwe[1] = 67; fwe[2] = 0;
	ret = of_changeset_add_prop_string(&cs, np, "compatible", "wacom,w9021");
	ret = ret ?: of_changeset_add_prop_u32(&cs, np, "reg", addr);
	ret = ret ?: of_changeset_add_prop_u32_array(&cs, np, "interrupts-extended", irq, 3);
	ret = ret ?: of_changeset_add_prop_u32_array(&cs, np, "flash-mode-gpios", fwe, 3);
	ret = ret ?: of_changeset_add_prop_u32(&cs, np, "vdd-supply", vdd->phandle);
	ret = ret ?: of_changeset_add_prop_u32(&cs, np, "touchscreen-x-mm", 226);
	ret = ret ?: of_changeset_add_prop_u32(&cs, np, "touchscreen-y-mm", 136);
	ret = ret ?: of_changeset_add_prop_bool(&cs, np, "touchscreen-inverted-y");
	ret = ret ?: of_changeset_add_prop_bool(&cs, np, "touchscreen-swapped-x-y");
	ret = ret ?: of_changeset_apply(&cs);
	of_node_put(np);
destroy:
	if (ret)
		of_changeset_destroy(&cs);
put:
	of_node_put(vdd);
	of_node_put(tlmm);
	of_node_put(bus);
	return ret;
}

static void __exit pen_exit(void)
{
	of_changeset_revert(&cs);
	of_changeset_destroy(&cs);
}
module_init(pen_init);
module_exit(pen_exit);
MODULE_DESCRIPTION("S Pen digitizer node for SM-P613");
MODULE_LICENSE("GPL");
