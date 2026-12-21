#!/bin/bash

 getString ()
 {
   string=`echo $1 | cut -d '=' -f 2-` 
   echo $string
 }

 getRuntime ()
 {
   startTime="$1"
   mins=$(( (SECONDS - startTime)/60 ))
   secs=$(( (SECONDS - startTime)%60 ))
   printf "%u:%02u" $mins $secs
 }

 toDeterministicLog ()
 {
   logFile="$1"
   sed -E -e 's,.*/coriolis-2.x/,,' \
          -e '/Cfg.so loaded/d'     \
          -e '/[KMG]b$/d'           \
          -e '/bytes$/d'            \
          -e '/[[:digit:]]s$/d'     \
          -e 's/0x[[:xdigit:]]{5,}\>/0xXXXXXXXX/' \
          -e 's/([[:digit:]]+ sec)/(X sec)/' \
          -e '/^(\.)|(--) +fifo32$/d'        \
          -e '/^(\.)|(--) +fifo32_u01$/d'    \
          -e '/^(\.)|(--) +fifo72$/d'        \
          -e '/^(\.)|(--) +fifo129$/d'       \
          -e '/^(\.)|(--) +shifter$/d'       \
          -e '/^(\.)|(--) +decod_model$/d'   \
          -e '/^(\.)|(--) +arm_core$/d'      \
          -e '/^(\.)|(--) +exec$/d'          \
          -e '/^(\.)|(--) +ifetch_model$/d'  \
          -e '/^(\.)|(--) +alu$/d'           \
          -e '/^(\.)|(--) +mem$/d'           \
          -e '/^(\.)|(--) +reg$/d'           \
          -e '/^(\.)|(--) +exec_model$/d'    \
          -e '/^(\.)|(--) +ifetch$/d'        \
          -e '/^(\.)|(--) +decod$/d'         \
          -e '/^(\.)|(--) +muxs$/d'          \
          -e '/^(\.)|(--) +ram$/d'           \
          -e '/^(\.)|(--) +accu$/d'          \
          -e '/^(\.)|(--) +muxe$/d'          \
          -e '/^(\.)|(--) +coeur$/d'         \
          -e '/^End of script/d'    \
          -e '/^Time spent/d'       \
          -e 's/yosys-abc-[[:alnum:]]+/yosys-abc-XXXX/'  \
          -e 's/^ABC: Memory = .*/ABC: Memory = DETER/'  \
          -e 's/Time = .*/Time = DETER/' \
          -i "${logFile}"
 }

 checkDeterminism ()
 {
   currentFile="$1"
       refFile="`echo $currentFile | sed s,logs,logs.$2,`.gz"

   if [ ! -f "$refFile" ]; then echo "N/A"; return; fi

  #echo $currentFile $refFile

   currentMD5=` cat $currentFile | md5sum | cut -f1 -d' '`
       refMD5=`zcat $refFile     | md5sum | cut -f1 -d' '`

  #echo $currentMD5 $refMD5
   if [ "$currentMD5" != "$refMD5" ]; then echo "---"; return; fi
   echo "DET"
 }

     refGittag="2c93175e6"
      runSetId="not_set"
      onGithub="false"
     gf180rule="gds"
 ihpsg13g2rule="gds"
   blifVersion="v68"
       runFPGA="true"
 while [ $# -gt 0 ]; do
   case $1 in
     --github-runner) echo "Github/runner mode..";
                      onGithub="true";;
     --run-set=*)     runSetId=`getString $1`;;
     --no-fpga)       runFPGA="false";;
     --gf180-drc)     gf180rule="drc";;
     --blif-v58)      blifVersion="v58";;
     --blif-v68)      blifVersion="v68";;
     --ihpsg13g2-drc) ihpsg13g2rule="drc";;
     --all-drc)       gf180rule="drc"
		      ihpsg13g2rule="drc";;
   esac
   shift
 done

 

 declare -A benchRules
 benchRules["adder/cmos"]="druc lvx"
 benchRules["adder/tsmc_c180"]="gds"
 benchRules["adder/freepdk45_c4m"]="gds"
 benchRules["AM2901/standart_cells/cmos"]="druc lvx"
 benchRules["AM2901/datapath"]="druc lvx"
 benchRules["6502/cmos"]="druc lvx"
 benchRules["arlet6502/original/cmos"]="druc lvx"
 benchRules["arlet6502/original/cmos350"]="lvx"
 benchRules["arlet6502/original/tsmc_c018"]="gds"
 benchRules["arlet6502/original/freepdk45_c4m"]="gds"
 benchRules["arlet6502/original/sky130_c4m"]="gds"
 benchRules["arlet6502/original/ihpsg13s2_c4m"]="${ihpsg13g2rule}"
 benchRules["arlet6502/original/gf180mcu_c4m"]="${gf180rule}"
 benchRules["arlet6502/original/gf180mcu_gf"]="${gf180rule}"
 benchRules["arlet6502/asic_fixed/ihpsg13g2_c4m"]="${ihpsg13g2rule}"
 benchRules["arlet6502/asic_serialized/ihpsg13g2_c4m"]="${ihpsg13g2rule}"
 benchRules["MIPS/microprogrammed"]="druc lvx"
 benchRules["MIPS/pipeline"]="druc lvx"
 benchRules["snx/cmos"]="druc lvx"
 benchRules["ao68000/tsmc_c018"]="gds"
 benchRules["ao68000/freepdk45_c4m"]="gds"
 benchRules["ao68000/sky130_c4m"]="gds"
 benchRules["ao68000/ihpsg13s2_c4m"]="${ihpsg13g2rule}"
 benchRules["ao68000/gf180mcu_gf"]="${gf180rule}"
 benchRules["RISC-V/Vex/cmos"]="druc lvx"
 benchRules["RISC-V/picorv32/sky130_c4m"]="gds"
 benchRules["RISC-V/picorv32/ihpsg13g2_c4m"]="${ihpsg13g2rule}"
 benchRules["RISC-V/picorv32/gf180mcu_gf"]="${gf180rule}"
 benchRules["ARM/cmos"]="druc lvx"
 benchRules["eFPGA/04x04"]="lvx"
 benchRules["eFPGA/04x08"]="lvx"
 benchRules["eFPGA/08x08"]="lvx"
 benchRules["eFPGA/08x16"]="layout"
 benchRules["eFPGA/16x16"]="layout"
 if [ "${onGithub}" = "true" ]; then
   benchRules["RingOscillator"]="druc lvx"
 else
   benchRules["RingOscillator"]="druc lvx asimut"
 fi
 benchRules["nmigen/ALU16"]="lvx druc gds"
 benchRules["RISC-V/Minerva/sky130_c4m"]="gds"
 benchRules["DCT/lvl0"]="layout"

 benchsSet1=""
 benchsSet1="${benchsSet1} adder/cmos"
 benchsSet1="${benchsSet1} AM2901/standart_cells/cmos"
#benchsSet1="${benchsSet1} AM2901/datapath/cmos"
 benchsSet1="${benchsSet1} 6502/cmos"
 benchsSet1="${benchsSet1} arlet6502/original/cmos"
#benchsSet1="${benchsSet1} arlet6502/original/cmos350"
 benchsSet2="${benchsSet2} MIPS/microprogrammed"
 benchsSet2="${benchsSet2} MIPS/pipeline"
#benchsSet1="${benchsSet1} snx/cmos"
 benchsSet2="${benchsSet2} RISC-V/Vex/cmos"
 benchsSet3="${benchsSet3} ARM/cmos"
 benchsSet1="${benchsSet1} RingOscillator"
#benchsSet1="${benchsSet1} nmigen/ALU16"
 benchsSet1="${benchsSet1} DCT/lvl0"

 if [ -e "../pdkmaster/C4M.Sky130" ]; then
   benchsSet5="${benchsSet5} arlet6502/original/sky130_c4m"
   benchsSet3="${benchsSet3} RISC-V/picorv32/sky130_c4m"
   benchsSet2="${benchsSet2} ao68000/sky130_c4m"
  #benchsSet4="${benchsSet4} RISC-V/Minerva/sky130_c4m"
 fi
 if [ -e "../../coriolis-pdk-gf180mcu" ]; then
   benchsSet5="${benchsSet5} arlet6502/original/gf180mcu_gf"
   benchsSet1="${benchsSet1} RISC-V/picorv32/gf180mcu_gf"
   benchsSet4="${benchsSet4} ao68000/gf180mcu_gf"
 fi
 if [ -e "../../coriolis-pdk-gf180mcu-c4m" ]; then
   benchsSet1="${benchsSet1} arlet6502/original/gf180mcu_c4m"
 fi
 if [ -e "../../coriolis-pdk-ihpsg13g2-c4m" ]; then
   benchsSet5="${benchsSet5} arlet6502/original/ihpsg13s2_c4m"
   benchsSet5="${benchsSet5} arlet6502/asic_fixed/ihpsg13g2_c4m"
   benchsSet5="${benchsSet5} arlet6502/asic_serialized/ihpsg13g2_c4m"
   benchsSet1="${benchsSet1} RISC-V/picorv32/ihpsg13g2_c4m"
   benchsSet4="${benchsSet4} ao68000/ihpsg13s2_c4m"
 fi
 if [ -e "/dsk/l1/jpc/crypted/soc/techno/etc/coriolis2/NDA/node180/tsmc_c018" ]; then
   benchsSet1="${benchsSet1} adder/tsmc_c180"
   benchsSet5="${benchsSet5} arlet6502/original/tsmc_c018"
   benchsSet3="${benchsSet3} ao68000/tsmc_c018"
 fi
#if [ -e "../../libre-soc/c4m-pdk-freepdk45" ]; then
#  benchsSet1="${benchsSet1} adder/freepdk45_c4m"
#  benchsSet1="${benchsSet1} arlet6502/original/freepdk45_c4m"
#  benchsSet5="${benchsSet5} ao68000/freepdk45_c4m"
#fi
 if [ "${runFPGA}" = "true" ]; then
   benchsSet1="${benchsSet1} eFPGA/04x04"
   benchsSet1="${benchsSet1} eFPGA/04x08"
   benchsSet1="${benchsSet1} eFPGA/08x08"
   benchsSet1="${benchsSet1} eFPGA/08x16"
   benchsSet5="${benchsSet5} eFPGA/16x16"
 fi

 crlenv="`pwd`/../bin/crlenv.py"
 if [ ! -x "${crlenv}" ]; then
   echo "[ERROR] gopy.sh: Unable to find crlenv.py script."
   echo "        (${crlenv})"
   exit 1
 fi
 if [ "${runSetId}" = "not_set" ]; then
   if [ "${gf180rule}" = "drc" ]; then
     echo "  o  DRC for GF 180 MCU enabled."
   fi
   if [ "${ihpsg13g2rule}" = "drc" ]; then
     echo "  o  DRC for IHP sg13g2 enabled."
   fi
   if [ "${runFPGA}" != "true" ]; then
     echo "  o  eFPGA benchmarks disableds."
   fi
 fi
     
#mode="stopOnFailure"
 mode="ignoreFailure"
# hline="+---+----+--------------------------------+------------+----------+-----------+"
#header="|Set| No |             bench              |    Rule    |  Runtime |  Status   |"
  hline="=====  ==  ==========================================  ================  ==========  ==========="
 header="Set    No  Bench                                       Rule                 Runtime  Status     "

 runSet () {
   setId="$1"
   benchCount=1

   logDir="`pwd`/logs"
   if [ ! -d "${logDir}" ]; then mkdir -p "${logDir}"; fi
   failedTag="`pwd`/runset-${setId}.failed"
   rm -f "${failedTag}"
   benchsSetName="benchsSet${setId}"
   for bench in ${!benchsSetName}; do
     rules="${benchRules[$bench]}"

    #statusLine="| %u | %2u | %-30s | %-10s | %10s | %-7s |"
     statusLine="%s  %2u  %-42s  %-16s  %10s  %-7s "
  
     if [ ! -d "${bench}" ]; then
       echo ""
       echo "[WARNING] No bench directory \"${bench}\", skipped."
       continue
     fi
     benchLogFile=`echo "${bench}" | sed 's,/,.,g'`.log
     benchLog="${logDir}/${benchLogFile}"
     rm -f "${benchLog}"
     echo -e "\n\n\n\n" >> ${benchLog}
     echo "=============================================================================" >> ${benchLog}
     echo "Running bench <${bench}> with rules \"${rules}\""                              >> ${benchLog}
     echo "=============================================================================" >> ${benchLog}
  
     case $setId in
       1) setIdStr="1    ";;
       2) setIdStr=" 2   ";;
       3) setIdStr="  3  ";;
       4) setIdStr="   4 ";;
       5) setIdStr="    5";;
       *) setIdStr="    X";;
     esac
     success="true"
     pushd ${bench} > /dev/null
     startTime="$SECONDS"
     ${crlenv} -- doit clean_flow --extras > /dev/null 2>&1
     for rule in ${rules}; do
       ${crlenv} -- doit -n 1 ${rule} reuse-blif="${blifVersion}" >> ${benchLog} 2>&1
      #${crlenv} -- doit -n 1 ${rule} >> ${benchLog} 2>&1
       if [ $? -ne 0 ]; then
         success="false"
         printf "${statusLine}\n" "$setIdStr" $benchCount "<${bench}>" "${rule}" "`getRuntime $startTime`" "FAILED"
         echo "* Bench <${bench}> \"${rule}\" failed" >> ${failedTag}
         if [ "${mode}" = "stopOnFailure" ]; then
           echo ""
           echo ""
           echo "[ERROR] gopy.sh: bench <${bench}> has failed."
           exit 1
         fi
         break
       fi
     done
    #blifFile="`ls *.blif 2>/dev/null`"
    #if [ ! -z "${blifFile}" ]; then
    #  blifV68="`basename ${blifFile} .blif`.v68.blif"
    #  mv "${blifFile}" "./non_generateds/${blifV68}"
    #fi
     ${crlenv} -- doit -n 1 clean_flow --extras >> ${benchLog} 2>&1
     if [ "${success}" = "true" ]; then
      #toDeterministicLog ${benchLog}
       deterministic=`checkDeterminism ${benchLog} ${refGittag}`
       printf "${statusLine}\n" "$setIdStr"  \
                                $benchCount  \
                                "<${bench}>" \
				"`echo \"${rules}\" | sed 's/ /,/g'`" \
				"`getRuntime $startTime`" \
				"success+${deterministic}"
     fi
     popd > /dev/null
     benchCount=`expr ${benchCount} + 1`
   done
  #echo "${hline}"
  #echo "|       | Benchs set ${setId} completed         |                                   |"
  #echo "${hline}"
 }


 timedRunSet () {
   args=""
   if [ "${gf180rule}"     != "gds"  ]; then args="${args} --gf180-drc";     fi
   if [ "${ihpsg13g2rule}" != "gds"  ]; then args="${args} --ihpsg13g2-drc"; fi
   if [ "${runFPGA}"       != "true" ]; then args="${args} --no-fpga";       fi
   startTime="$SECONDS"
   setId="$1"
   rvalue=0
   ../bin/gopy.sh --run-set=${setId} ${args}
   if [ $? -ne 0 ]; then rvalue=1; fi
   printf "           **Benchs set %u completed** %45s\n" "${setId}" "`getRuntime $startTime`"
   exit $rvalue
 }


 if [ "${runSetId}" = "not_set" ]; then
   echo ""
   echo "${hline}"
   echo "${header}"
   echo "${hline}"
   timedRunSet 1 &
   timedRunSet 2 &
   timedRunSet 3 &
   timedRunSet 4 &
   timedRunSet 5 &
   wait
   echo "${hline}"
   echo ""
   if [ -e "`pwd`/runset-1.failed" ]; then exit 1; fi
   if [ -e "`pwd`/runset-2.failed" ]; then exit 1; fi
   if [ -e "`pwd`/runset-3.failed" ]; then exit 1; fi
   if [ -e "`pwd`/runset-4.failed" ]; then exit 1; fi
   if [ -e "`pwd`/runset-5.failed" ]; then exit 1; fi
 else
   runSet ${runSetId}
 fi
 
 exit 0
