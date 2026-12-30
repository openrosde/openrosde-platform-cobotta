#!/bin/bash

# This script explains why the COBOTTA robot has no Chrony service to restart, as 'RESTART-CHRONY-SERVICE.bash' calls it when 'cobotta-ros1' is the active platform.
# It runs with every 'OPENROSDE_*' variable exported by 'scripts/load-openrosde-env.bash'.
#
# Usage: bash ./scripts/cobotta-ros1/restart-chrony-service.bash

################################################################################

# Explain why the COBOTTA has no other clock to resync.
echo "COBOTTA Chrony restart is not applicable. OpenRoSDE drives the real robot from the computer inside the arm, whose clock is the one of the host machine."
