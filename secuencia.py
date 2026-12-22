"""Reproduce las transiciones automáticas de la transcripción ST con señales ya procesadas.

No interpreta el programa completo. Los valores de temporizadores y flancos son datos
de prueba. No se conectan entradas o salidas físicas.
"""
from pathlib import Path
import re
import unittest

ST = Path(__file__).resolve().parents[1] / "st"
BODY = (ST / "FB_CONVEYOR_cuerpo.st").read_text(encoding="utf-8")
MAIN = (ST / "PLC_PRG_cuerpo.st").read_text(encoding="utf-8")
PATTERN = re.compile(
    r"E_CONVEYORSTATE\.(\w+)\s*:\s*IF\s+(NOT\s+)?([\w.]+)\s+THEN\s+"
    r"ST_INT\s*:=\s*E_CONVEYORSTATE\.(\w+)\s*;\s*END_IF"
)
RULES = {state: (signal, bool(neg), target)
         for state, neg, signal, target in PATTERN.findall(BODY)}


def step(state, *signals):
    name, negated, target = RULES[state]
    return target if (name in signals) != negated else state


class Control(unittest.TestCase):
    def test_forward_sequence(self):
        state = "FREE"
        trace = [state]
        for inputs in [("I_XRDY_SND",), (), ("S_RTDEBOUNCE.Q",),
                       ("I_XRDY_RCV",), ("F_STOP.Q",)]:
            state = step(state, *inputs)
            trace.append(state)
        print(" > ".join(trace))
        self.assertEqual(trace, ["FREE", "RECV", "BUSY", "SEND", "XFER", "FREE"])

    def test_hold_until_input(self):
        self.assertEqual(step("FREE"), "FREE")
        self.assertEqual(step("RECV", "I_XRDY_SND"), "RECV")
        self.assertEqual(step("BUSY"), "BUSY")
        self.assertEqual(step("SEND"), "SEND")
        self.assertEqual(step("XFER"), "XFER")

    def test_three_sections(self):
        compact = "".join(MAIN.split())
        for token in ("FORI:=1TO3DO", "XRDYSND[I-1]", "XRDYRCV[I+1]", "FBCINTA[I]("):
            self.assertIn(token, compact)

    def test_error_id(self):
        enum = (ST / "E_CONVEYORSTATE.st").read_text(encoding="utf-8")
        self.assertRegex(enum, r"ERROR\s*:=\s*5\b")


if __name__ == "__main__":
    unittest.main(verbosity=2)
