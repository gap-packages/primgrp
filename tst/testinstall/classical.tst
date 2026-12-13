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

# Over a field of more than 256 elements the vectors are not compressed, and
# the keys come from a table instead of NumberFFVector.
gap> act := PRIMGRP_ClassicalAction(["L",[2,343],1], ["spaces",1]);;
gap> act.n;
344
gap> IsSSortedList(act.keys) and act.keys = List(act.pts, v -> NumberFFVector(v, 343));
true

# GAP may give its groups other forms; that renumbers the points, but the
# entries still name their groups.  build is an entry's group on the points
# of act.
gap> build := function(act, deg, nr)
>   return Group(Concatenation(act.socle, List(PRIMGrp(deg,nr)[9][3],
>                a -> PRIMGRP_ClassicalAutomorphism(act, a))));
> end;;

# SU(4,3) with the form diag(1,1,1,-1), whose determinant is not a square in
# GF(3).  The Frobenius of that basis needs delta beside it to name the same
# cosets; without it, 280/14 = <T,phi> and 280/16 = <T,delta phi> trade
# places, and so do 17 and 19, the same with delta^2 added.
gap> F := GF(9);; J := InvariantSesquilinearForm(SU(4,3)).matrix;;
gap> J2 := DiagonalMat([1,1,1,-1]*One(F));;
gap> h := function(u,v) return u*J*List(v,x->x^3); end;;
gap> C := [];;
gap> for i in [1..4] do
>   Add(C, First(F^4, v -> h(v,v) = J2[i][i] and ForAll(C, c -> IsZero(h(v,c)))));
> od;
gap> M := Group(List(GeneratorsOfGroup(SU(4,3)), g -> C*g*C^-1));;
gap> SetInvariantSesquilinearForm(M, rec(matrix := J2));;
gap> cm := PRIMGRP_ClassicalModuleOf("unitary", M, 3);; cm.frobdelta;
1
gap> act := PRIMGRP_ClassicalActionOn(cm, ["spaces",1]);;
gap> List([13..20], nr -> PrimitiveIdentification(build(act, 280, nr)));
[ 13, 14, 15, 16, 17, 18, 19, 20 ]
gap> cm.frobdelta := 0;; act := PRIMGRP_ClassicalActionOn(cm, ["spaces",1]);;
gap> List([13..20], nr -> PrimitiveIdentification(build(act, 280, nr)));
[ 13, 16, 15, 14, 19, 18, 17, 20 ]

# Sp(6,3) and Omega(5,5) on forms that are not antidiagonal: delta and the
# seeds are read off whatever form the group carries.
gap> C := IdentityMat(6, GF(3));; for i in [1..5] do C[i][i+1] := Z(3)^0; od;
gap> M := Group(List(GeneratorsOfGroup(Sp(6,3)), g -> C*g*C^-1));;
gap> SetInvariantBilinearForm(M, rec(matrix :=
>      C*InvariantBilinearForm(Sp(6,3)).matrix*TransposedMat(C)));;
gap> act := PRIMGRP_ClassicalActionOn(
>      PRIMGRP_ClassicalModuleOf("symplectic", M, 3), ["spaces",1]);;
gap> List([1,2], nr -> PrimitiveIdentification(build(act, 364, nr)));
[ 1, 2 ]
gap> C := IdentityMat(5, GF(5));; for i in [1..4] do C[i][i+1] := Z(5)^0; od;
gap> M := Group(List(GeneratorsOfGroup(Omega(0,5,5)), g -> C*g*C^-1));;
gap> SetInvariantQuadraticForm(M, rec(matrix :=
>      C*InvariantQuadraticForm(Omega(0,5,5)).matrix*TransposedMat(C)));;
gap> cm := PRIMGRP_ClassicalModuleOf("orthogonal", M, 5);;
gap> List([6,7], nr -> PrimitiveIdentification(build(
>      PRIMGRP_ClassicalActionOn(cm, ["nondegenerate",1,-1]), 300, nr)));
[ 6, 7 ]
gap> List([1,2], nr -> PrimitiveIdentification(build(
>      PRIMGRP_ClassicalActionOn(cm, ["nondegenerate",1,1]), 325, nr)));
[ 1, 2 ]

# The graph automorphism exists only for the middle subspaces of the L series.
gap> act := PRIMGRP_ClassicalAction(["L",[2,11],1], ["quadratics"]);;
gap> PRIMGRP_ClassicalAutomorphism(act, [0,0,1]);
Error, PRIMGRP_ClassicalAutomorphism: no graph automorphism here

#
gap> STOP_TEST("classical.tst", 1);
