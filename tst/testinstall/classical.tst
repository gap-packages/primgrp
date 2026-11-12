gap> START_TEST("classical.tst");

# Entries built as a classical group on a variety of its module, one of each
# kind: irreducible quadratics, nonisotropic points, Sp(4,4) for B(2,4),
# totally isotropic lines, lines of PG(3,3) with the graph automorphism, and
# nonsingular points of both types.  Each is the entry it stands for: the
# order is computed from the generators, and the library identifies it.
gap> l := [[55,2],[63,2],[85,2],[112,4],[130,5],[300,7],[325,2]];;
gap> List(l, p -> PRIMGrp(p[1],p[2])[8][1]);
[ "L", "2A", "B", "2A", "L", "B", "B" ]
gap> for p in l do Print(PRIMGrp(p[1],p[2])[9], "\n"); od;
[ "cl", [ "quadratics" ], [ [ 1, 0 ] ] ]
[ "cl", [ "nondegenerate", 1 ], [ [ 0, 1 ] ] ]
[ "cl", [ "spaces", 1 ], [ [ 0, 1 ] ] ]
[ "cl", [ "spaces", 2 ], [ [ 1, 1 ] ] ]
[ "cl", [ "spaces", 2 ], [ [ 1, 0 ], [ 0, 0, 1 ] ] ]
[ "cl", [ "nondegenerate", 1, -1 ], [ [ 1, 0 ] ] ]
[ "cl", [ "nondegenerate", 1, 1 ], [ [ 1, 0 ] ] ]
gap> gs := List(l, p -> Group(GeneratorsOfGroup(PrimitiveGroup(p[1],p[2]))));;
gap> List(gs, Size) = List(l, p -> PRIMGrp(p[1],p[2])[2]);
true
gap> List(gs, PrimitiveIdentification) = List(l, p -> p[2]);
true

# Points are numbered in the order of their normed vectors, so the group does
# not depend on the generators GAP gives the socle.
gap> act := PRIMGRP_ClassicalAction(["2A",[2,3],1], ["nondegenerate",1]);;
gap> IsSSortedList(act.keys) and act.keys = List(act.pts, v -> NumberFFVector(v, 9));
true

# The graph automorphism exists only for the middle subspaces of the L series.
gap> act := PRIMGRP_ClassicalAction(["L",[2,11],1], ["quadratics"]);;
gap> PRIMGRP_ClassicalAutomorphism(act, [0,0,1]);
Error, PRIMGRP_ClassicalAutomorphism: no graph automorphism here

#
gap> STOP_TEST("classical.tst", 1);
