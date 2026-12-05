#!/usr/bin/env python3

import sys
import traceback
from   coriolis  import CRL
from   coriolis  import helpers
helpers.loadUserSettings()
from   coriolis.helpers.io import ErrorMessage, WarningMessage
from   coriolis.helpers    import trace, l, u, n
from   coriolis            import plugins
from   coriolis.Hurricane  import DbU, Breakpoint, Cell
from   coriolis.plugins.block.block          import Block
from   coriolis.plugins.block.configuration  import IoPin, GaugeConf
from   coriolis.plugins.block.spares         import Spares
from   coriolis.plugins.core2chip.niolib     import CoreToChip
from   coriolis.plugins.chip.configuration   import ChipConf
from   coriolis.plugins.chip.chip            import Chip


af = CRL.AllianceFramework.get()


def scriptMain ( **kw ):
    """The mandatory function to be called by Coriolis CGT/Unicorn."""
    global af
    rvalue = True
    try:
       #helpers.setTraceLevel( 550 )
       #Breakpoint.setStopLevel( 100 )
        af  = CRL.AllianceFramework.get()
        env = af.getEnvironment()
        env.setCLOCK( 'do_not_recognize_ck' )

        buildChip = False
        cell, editor = plugins.kwParseMain( **kw )
        cell = af.getCell( 'matrix_8_16_flat', CRL.Catalog.State.Logical|CRL.Catalog.State.Physical )
        if editor:
            editor.setCell( cell ) 
        hspace = 10
        vspace = 10
        ioPadsSpec = []
        ioPinsSpec = [ (IoPin.SOUTH|IoPin.A_BEGIN, 'clk_bot_x{}',   vspace+2, vspace, range(1, 9))
                     ,
                     ]
        conf = ChipConf( cell, ioPins=ioPinsSpec, ioPads=ioPadsSpec ) 
        conf.ioPinsInTracks = True
       # 'PrePlaced' / 'Uniform' / 'Targeted' / 'Disabled'
        conf.cfg.etesian.densificationMode                = 'PrePlaced'
        conf.cfg.etesian.densificationTargetDensity       = 1.0
        conf.cfg.etesian.densificationMaxFactor           = 5.0
        conf.cfg.etesian.densificationNbRampSteps         = 1
        conf.cfg.etesian.densificationTargetedStrength    = 0.5
        conf.cfg.etesian.densificationKeepThroughDetailed = True
        conf.cfg.anabatic.globalIterations   = 30
        conf.cfg.anabatic.topRoutingLayer    = 'METAL5'
        conf.cfg.etesian.spaceMargin         = 0.30
        conf.cfg.katana.eventsLimit          = 5000000
        conf.cfg.katana.searchHalo           = 1
        conf.cfg.katana.maxFlatEdgeOverflow  = 300
        conf.cfg.katana.hTracksReservedLocal = 12
        conf.cfg.katana.vTracksReservedLocal = 12
        conf.cfg.katana.hTracksReservedMin   = 6
        conf.cfg.katana.vTracksReservedMin   = 6
        conf.cfg.katana.trackFill            = 0
        conf.cfg.katana.runRealignStage      = True
        conf.cfg.katana.runPackStage         = False
        conf.cfg.katana.dumpMeasures         = True
        conf.useSpares = False
        conf.useHFNS   = False
        conf.editor = editor
        blockBuilder = Block( conf )
        cell.setTerminalNetlist( False )
        rvalue = blockBuilder.doPnR()
        blockBuilder.save()
    except Exception as e:
        helpers.io.catch( e )
        rvalue = False
    sys.stdout.flush()
    sys.stderr.flush()
    rvalue = True
    return rvalue


if __name__ == '__main__':
    rvalue = scriptMain()
    shellRValue = 0 if rvalue else 1
    sys.exit( shellRValue )
