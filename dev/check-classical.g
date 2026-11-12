#############################################################################
##
##  This file is part of the PrimGrp package for GAP.
##
##  Copyright of PrimGrp belongs to its developers; see the manual,
##  PackageInfo.g and the git log for details.
##
##  SPDX-License-Identifier: GPL-2.0-or-later
##
##  Check every entry stored as ["cl", <variety>, <auts>] against what the
##  entry claims, from the group the data file builds:
##
##      gap -q -b -A --quitonbreak -l "ROOT;" -c 'chk_degrees:=[63,3240];;' \
##          dev/check-classical.g
##
##  The order is computed from the generators, not set from field 2; the
##  group must be primitive with the stored suborbits, and below degree 4096
##  PrimitiveIdentification must give the entry's own number.
##
LoadPackage("primgrp");
SetInfoLevel(InfoWarning, 0);

CHK_Check := function()
  local bad, n, deg, nr, e, g, h, sub;
  bad := [];
  n := 0;
  for deg in chk_degrees do
    for nr in [1..NrPrimitiveGroups(deg)] do
      e := PRIMGrp(deg, nr);
      if not (IsList(e[9]) and Length(e[9]) = 3 and e[9][1] = "cl") then
        continue;
      fi;
      n := n + 1;
      g := PrimitiveGroup(deg, nr);
      h := GroupWithGenerators(GeneratorsOfGroup(g));
      sub := Set(Collected(OrbitLengthsDomain(Stabilizer(h, 1), [2..deg])));
      if NrMovedPoints(h) <> deg or Size(h) <> e[2]
         or not IsPrimitive(h, [1..deg]) or sub <> Set(e[5])
         or (deg < 4096 and PrimitiveIdentification(h) <> nr) then
        Add(bad, [deg, nr]);
        Print("BAD ", deg, "/", nr, " ", e[9], "\n");
      fi;
    od;
    Unbind(PRIMGRP[deg]);
  od;
  Print("CHECKED ", n, " entries, ", Length(bad), " bad\n");
end;

CHK_Check();
QUIT;
