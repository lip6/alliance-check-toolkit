
from Hurricane import DebugSession

#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wadr2(3)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wdata2(17)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.not_r_valid(13)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.decod_inst.not_aux188' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wadr1(1)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wadr2(1)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.not_inval_adr1(0)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.r_r10(22)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wadr2(2)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wadr1(1)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.wadr1(2)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.not_inval_adr2(2)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.na3_x1_305_sig' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.ao22_x2_182_sig' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.oa2ao222_x2_493_sig' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.not_p446_6_def_56' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'arm_core_i.decod_i.reg_bank.not_wadr2(2)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'core.decod_i.reg_bank.not_p446_6_def_49' ) )
# Pb @( , ) M3 not moved, while it as the space to do so.
#DebugSession.addToTrace( katana.getCell().getNet( 'core.decod_i.reg_bank.noa2ao222_x1_23_sig' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'core.exec_i.shifter_0.aux395' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'core.exec_i.shifter_0.not_shift(4)' ) )
# Pb <id:640947 Horizontal core.decod_i.reg_bank.na4_x1_535_sig METAL2 [2530.0L 5480.0L]>
#DebugSession.addToTrace( katana.getCell().getNet( 'core.decod_i.reg_bank.na4_x1_535_sig' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'mem_adr_to_pad(9)' ) )
# o  LVS errors:
#    - Short circuit between 2 nets:
#      | "core.decod_i_f_wadr1(0)".
#      | "core.decod_i_f_reg_bank_f_rtlcarry_0(16)".
#      + Shorted components:
#        > T A:&<id:600832 Horizontal core.decod_i_f_wadr1(0) METAL2 [3785.0L 6680.0L] [3895.0L 6680.0L] 2.0L>
#        | T B:&<id:1146206 Vertical core.decod_i_f_reg_bank_f_rtlcarry_0(16) METAL2 [3785.0L 6675.0L] [3785.0L 6680.0L] 2.0L>
#        | Shorting @<Box 3784.0L 6679.0L 3786.0L 6681.0L>
#DebugSession.addToTrace( katana.getCell().getNet( 'core.decod_i_f_wadr1(0)' ) )
#DebugSession.addToTrace( katana.getCell().getNet( 'core.decod_i_f_reg_bank_f_rtlcarry_0(16)' ) )
