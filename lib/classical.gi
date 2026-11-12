#############################################################################
##
##  This file is part of the PrimGrp package for GAP.
##
##  Copyright of PrimGrp belongs to its developers; see the manual,
##  PackageInfo.g and the git log for details.
##
##  SPDX-License-Identifier: GPL-2.0-or-later
##
##  Classical groups acting on a variety of their natural module.
##
##  An almost simple primitive group with classical socle T usually acts on an
##  orbit of objects attached to the natural module: points, totally isotropic
##  subspaces, nondegenerate points, binary quadratic forms.  Each object is
##  mapped to a projective point of a representation space R of the module,
##  through the exterior power for subspaces and the symmetric square for
##  forms, so that the group acts on R by matrices and an object's image is a
##  matrix product.
##
##      object  -->  normed vector of R  -->  integer key  -->  point
##
##  The points are the orbit of one seed object under T, numbered in the order
##  of their normed vectors, which does not depend on the generators GAP gives
##  T.  The group between T and its normaliser is named by cosets of T, as the
##  outer automorphisms delta^i phi^j gamma^k: see PGClassicalVarietyGroup.
##

#############################################################################
##
#F  PRIMGRP_ClassicalModule( <socle> ) . . . . the natural module of a socle
##
##  <socle> is a socle type as field 8 stores it, such as ["2A",[3,8],1].
##  Return the quasisimple matrix group whose image is that socle, its form,
##  and a diagonal automorphism delta, as a record.
##
##  GAP gives SU, Sp and Omega(0,d,q) antidiagonal forms, so that e_1, ..., e_k
##  span a totally isotropic space for k <= d/2; the quadratic form of
##  Omega(0,2n+1,q) is x_1 x_d + ... + x_n x_(n+2) + c x_(n+1)^2 with c a
##  square.  The seeds below rely on that, so it is checked; a change in GAP
##  fails here rather than building a different group.
##
##  delta is diag(z,1,...,1) for the L series, diag(z,1,...,1,z^-q) in GU,
##  the similitude diag(z,...,z,1,...,1) of multiplier z for Sp, and
##  diag(z,1,...,1,z^-1) in SO(2n+1,q), whose spinor norm is the nonsquare z.
##  Here z is the primitive root of the field of the module.
##
##  For even q, Omega(2n+1,q) is Sp(2n,q) acting on the quotient by the
##  radical, and its singular subspaces are the totally isotropic ones there,
##  so type B in even characteristic is built from Sp.
##
BindGlobal("PRIMGRP_ClassicalModule",function(socle)
  local ser,n,q,d,Q,F,z,one,M,form,anti,delta,kind,i;
  ser:=socle[1];
  n:=socle[2][1];
  q:=socle[2][2];

  if ser = "L" then
    kind:="linear";
    d:=n;
    Q:=q;
    M:=SL(d,q);
  elif ser = "2A" then
    kind:="unitary";
    d:=n+1;
    Q:=q^2;
    M:=SU(d,q);
  elif ser = "C" or (ser = "B" and q mod 2 = 0) then
    kind:="symplectic";
    d:=2*n;
    Q:=q;
    M:=Sp(d,q);
  elif ser = "B" then
    kind:="orthogonal";
    d:=2*n+1;
    Q:=q;
    M:=Omega(0,d,q);
  else
    Error("no classical module for socle series ",ser);
  fi;

  F:=GF(Q);
  z:=PrimitiveRoot(F);
  one:=One(F);
  anti:=NullMat(d,d,F);
  delta:=IdentityMat(d,F);
  if kind = "linear" then
    form:=fail;
    delta[1][1]:=z;
  elif kind = "unitary" then
    form:=InvariantSesquilinearForm(M).matrix;
    for i in [1..d] do
      anti[i][d+1-i]:=one;
    od;
    delta[1][1]:=z;
    delta[d][d]:=z^-q;
  elif kind = "symplectic" then
    form:=InvariantBilinearForm(M).matrix;
    for i in [1..n] do
      anti[i][d+1-i]:=one;
      anti[d+1-i][i]:=-one;
      delta[i][i]:=z;
    od;
  else
    form:=InvariantQuadraticForm(M).matrix;
    for i in [1..n] do
      anti[i][d+1-i]:=one;
    od;
    # GAP takes 1/4 here; any nonzero square leaves the seeds' types alone
    anti[n+1][n+1]:=form[n+1][n+1];
    if IsZero(anti[n+1][n+1]) or LogFFE(anti[n+1][n+1],z) mod 2 <> 0 then
      Error("PRIMGRP_ClassicalModule: the form of ",ser,"(",n,",",q,
            ") has no square coefficient at x_",n+1,"^2");
    fi;
    delta[1][1]:=z;
    delta[d][d]:=z^-1;
  fi;
  if form <> fail and form <> anti then
    Error("PRIMGRP_ClassicalModule: GAP's form for ",ser,"(",n,",",q,
          ") is not the antidiagonal one this construction assumes");
  fi;

  return rec(kind:=kind, d:=d, F:=F, Q:=Q, p:=Characteristic(F),
             f:=DegreeOverPrimeField(F), z:=z, form:=form,
             gens:=GeneratorsOfGroup(M), delta:=ImmutableMatrix(F,delta));
end);

#############################################################################
##
#F  PRIMGRP_ExteriorPower( <g>, <k> ) . . . . . the matrix of g on k-vectors
#F  PRIMGRP_SymmetricSquare( <g> ) . . . . . . . . . . . . the matrix on forms
##
##  The k-th exterior power acts on the coordinates indexed by the k-subsets
##  of [1..d] in the order Combinations gives them.  Rows acting from the
##  right, the entry at [I,J] is the minor of <g> on rows I and columns J, and
##  the Pluecker vector of the span of the rows of a k x d matrix X is the
##  list of its maximal minors.  The span of e_1, ..., e_k is the first unit
##  vector.
##
##  A binary quadratic form a x^2 + b xy + c y^2 is the vector [a,b,c], and
##  PRIMGRP_SymmetricSquare(<g>) is the matrix that substitutes (x,y)g for
##  (x,y).  This is an antihomomorphism, so the matrices of a generating set of
##  a group still generate its image.
##
BindGlobal("PRIMGRP_ExteriorPower",function(g,k)
  local sets;
  if k = 1 then
    return g;
  fi;
  sets:=Combinations([1..Length(g)],k);
  return List(sets,I->List(sets,J->DeterminantMat(g{I}{J})));
end);

BindGlobal("PRIMGRP_SymmetricSquare",function(g)
  local a,b,c,d;
  a:=g[1][1];
  b:=g[1][2];
  c:=g[2][1];
  d:=g[2][2];
  return [ [ a^2,   2*a*c,     c^2 ],
           [ a*b,   a*d+b*c,   c*d ],
           [ b^2,   2*b*d,     d^2 ] ];
end);

#############################################################################
##
#F  PRIMGRP_ClassicalVariety( <cm>, <variety> ) . . its seed and representation
##
##  The varieties a data file may name, for the module <cm> of
##  PRIMGRP_ClassicalModule:
##
##    ["spaces",k]            the totally isotropic, or for the L series all,
##                            k-spaces, 1 <= k <= d/2; ["spaces",1] are the
##                            points of the polar or projective space
##    ["nondegenerate",1]     the nonisotropic points of a unitary space
##    ["nondegenerate",1,e]   the nonsingular points of Omega(2n+1,q), q odd,
##                            whose perpendicular space is of type O^e(2n,q)
##    ["quadratics"]          the irreducible binary quadratic forms up to a
##                            scalar, for SL(2,q)
##
##  Return a record with the function rep from matrices of the module to
##  matrices of the representation space, and the seed, a vector of that
##  space.  For the k-spaces of the L series with d = 2k >= 4 it also carries
##  the matrix gamma that takes a k-space to its annihilator under the standard
##  dot product.  That is the graph automorphism, g -> g^-T on the group.
##
##  For Omega(2n+1,q) and its form x_1 x_d + ... + x_n x_(n+2) + c x_(n+1)^2,
##  the perpendicular space of e_(n+1) is the sum of n hyperbolic planes,
##  of type O^+; that of e_1 + z e_d contains e_1 - z e_d and e_(n+1), on which
##  the form -z a^2 + c b^2 is anisotropic for c a square, so it is of type O^-.
##
BindGlobal("PRIMGRP_ClassicalVariety",function(cm,variety)
  local d,n,F,one,k,rep,seed,gamma,sets,I,J,val;
  d:=cm.d;
  F:=cm.F;
  one:=One(F);
  gamma:=fail;
  val:=one;

  if variety[1] = "spaces" then
    k:=variety[2];
    if not (1 <= k and 2*k <= d) then
      Error("PRIMGRP_ClassicalVariety: no ",k,"-spaces in dimension ",d);
    fi;
    rep:=g->PRIMGRP_ExteriorPower(g,k);
    seed:=ListWithIdenticalEntries(Binomial(d,k),Zero(F));
    seed[1]:=one;
    # in dimension 2 the annihilator map is inner, g^-T being a conjugate of g
    if cm.kind = "linear" and 2*k = d and k > 1 then
      sets:=Combinations([1..d],k);
      gamma:=NullMat(Length(sets),Length(sets),F);
      for I in sets do
        J:=Difference([1..d],I);
        gamma[Position(sets,I)][Position(sets,J)]:=
          SignPerm(PermList(Concatenation(I,J)))*one;
      od;
    fi;

  elif variety[1] = "nondegenerate" and variety[2] = 1
       and cm.kind = "unitary" and Length(variety) = 2 then
    # e_1 + z e_d has norm z + z^q, which is not zero
    rep:=IdFunc;
    seed:=ListWithIdenticalEntries(d,Zero(F));
    seed[1]:=one;
    seed[d]:=cm.z;
    val:=seed*cm.form*List(seed,x->x^RootInt(cm.Q,2));

  elif variety[1] = "nondegenerate" and variety[2] = 1
       and cm.kind = "orthogonal" and Length(variety) = 3 then
    rep:=IdFunc;
    n:=(d-1)/2;
    seed:=ListWithIdenticalEntries(d,Zero(F));
    if variety[3] = 1 then
      seed[n+1]:=one;
    elif variety[3] = -1 then
      seed[1]:=one;
      seed[d]:=cm.z;
    else
      Error("PRIMGRP_ClassicalVariety: the type of a space is +1 or -1");
    fi;
    val:=seed*cm.form*seed;

  elif variety[1] = "quadratics" and cm.kind = "linear" and d = 2 then
    # x^2 + b xy + c y^2 with t^2 + b t + c the minimal polynomial of a
    # primitive element of GF(q^2)
    rep:=PRIMGRP_SymmetricSquare;
    k:=Z(cm.Q^2);
    seed:=[ one, -(k+k^cm.Q), k^(cm.Q+1) ];

  else
    Error("PRIMGRP_ClassicalVariety: no variety ",variety," for the ",
          cm.kind," module of dimension ",d);
  fi;

  if IsZero(val) then
    Error("PRIMGRP_ClassicalVariety: the seed of ",variety," is singular");
  fi;
  return rec(rep:=rep, seed:=ImmutableVector(F,seed), gamma:=gamma);
end);

#############################################################################
##
#F  PRIMGRP_ClassicalAction( <socle>, <variety> ) . . . . the socle, on points
##
##  The points: the orbit of the seed under the socle, as sorted normed
##  vectors, with their integer keys from NumberFFVector, which numbers the
##  vectors in their sorted order.  The socle as permutations of them.
##
##  The orbit is found a round at a time, all new points times each generator
##  in one matrix product, which is what makes it fast.  The image of every
##  point under every generator is then known, so the socle's generators come
##  for free.
##
##  The last result is kept: the siblings of a degree share their points.
##
BindGlobal("PRIMGRP_ClassicalLast", rec(key:=fail));

BindGlobal("PRIMGRP_ClassicalAction",function(socle,variety)
  local key,cm,var,F,Q,mats,rows,keys,known,imgs,first,last,front,
        i,v,k,n,pos,pts,gens,L,g,r;
  key:=[socle,variety];
  if PRIMGRP_ClassicalLast.key = key then
    return PRIMGRP_ClassicalLast.action;
  fi;

  cm:=PRIMGRP_ClassicalModule(socle);
  var:=PRIMGRP_ClassicalVariety(cm,variety);
  F:=cm.F;
  Q:=cm.Q;
  mats:=List(cm.gens,g->ImmutableMatrix(F,var.rep(g)));

  v:=NormedRowVector(var.seed);
  rows:=[v];
  keys:=[NumberFFVector(v,Q)];
  known:=[keys[1]];
  imgs:=List(mats,m->[]);
  first:=1;
  while first <= Length(rows) do
    last:=Length(rows);
    front:=ImmutableMatrix(F,rows{[first..last]});
    for i in [1..Length(mats)] do
      for v in front*mats[i] do
        v:=NormedRowVector(v);
        k:=NumberFFVector(v,Q);
        Add(imgs[i],k);
        if not k in known then
          AddSet(known,k);
          Add(rows,v);
          Add(keys,k);
        fi;
      od;
    od;
    first:=last+1;
  od;

  n:=Length(rows);
  pos:=List(keys,k->PositionSorted(known,k));
  pts:=[];
  for i in [1..n] do
    pts[pos[i]]:=rows[i];
  od;
  gens:=[];
  for g in imgs do
    L:=[];
    for i in [1..n] do
      L[pos[i]]:=PositionSorted(known,g[i]);
    od;
    Add(gens,PermList(L));
  od;

  r:=rec(cm:=cm, n:=n, keys:=known, pts:=ImmutableMatrix(F,pts),
         socle:=gens, delta:=ImmutableMatrix(F,var.rep(cm.delta)),
         gamma:=var.gamma, frob:=fail, auts:=[]);
  if r.gamma <> fail then
    r.gamma:=ImmutableMatrix(F,r.gamma);
  fi;
  PRIMGRP_ClassicalLast.key:=key;
  PRIMGRP_ClassicalLast.action:=r;
  return r;
end);

#############################################################################
##
#F  PRIMGRP_ClassicalPosition( <act>, <k> ) . . . . . . the point with key k
#F  PRIMGRP_ClassicalMatrixPerm( <act>, <M> ) . . .  a matrix, on the points
#F  PRIMGRP_ClassicalFrobenius( <act> ) . . . . . . . . x -> x^p, on the points
##
##  The permutation of the points of <act> induced by a matrix <M> of the
##  representation space, and by the field automorphism on the coordinates.
##  A key outside the points is an error.
##
##  The Frobenius maps normed vectors to normed ones, so it acts on the keys
##  alone: NumberFFVector numbers the vectors in their sorted order, so the
##  base Q digits of a key are the positions of its coordinates among the
##  sorted elements of GF(Q), and x -> x^p permutes the digits.  That spares
##  converting every point to a list and back.
##
BindGlobal("PRIMGRP_ClassicalPosition",function(act,k)
  local i;
  i:=PositionSorted(act.keys,k);
  if i > act.n or act.keys[i] <> k then
    Error("PRIMGRP_ClassicalAction: an automorphism does not preserve ",
          "the points");
  fi;
  return i;
end);

BindGlobal("PRIMGRP_ClassicalMatrixPerm",function(act,M)
  local Q;
  Q:=act.cm.Q;
  return PermList(List(act.pts*M,
    v->PRIMGRP_ClassicalPosition(act,NumberFFVector(NormedRowVector(v),Q))));
end);

BindGlobal("PRIMGRP_ClassicalFrobenius",function(act)
  local Q,els,pi,N,L,key,k,w,pw,i,d;
  if act.frob <> fail then
    return act.frob;
  fi;
  Q:=act.cm.Q;
  els:=AsSSortedList(act.cm.F);
  pi:=List(els,x->PositionSorted(els,x^act.cm.p)-1);
  N:=Length(act.pts[1]);
  L:=[];
  for key in act.keys do
    k:=key;
    w:=0;
    pw:=1;
    for i in [1..N] do
      d:=RemInt(k,Q);
      w:=w+pi[d+1]*pw;
      k:=QuoInt(k,Q);
      pw:=pw*Q;
    od;
    Add(L,PRIMGRP_ClassicalPosition(act,w));
  od;
  act.frob:=PermList(L);
  return act.frob;
end);

#############################################################################
##
#F  PRIMGRP_ClassicalAutomorphism( <act>, <aut> ) . . . . an outer automorphism
##
##  The permutation of the points of <act> induced by delta^i phi^j gamma^k,
##  for <aut> = [i,j] or [i,j,k]: first delta^i, then the field automorphism
##  phi: x -> x^p on the coordinates j times, then the graph automorphism
##  gamma^k.  Since (v delta^i)^phi^j = v^phi^j (delta^i)^phi^j, that is
##  phi^j on the points followed by the matrix (delta^i)^phi^j gamma^k.
##
##  phi preserves each variety because GAP's forms have their entries in the
##  prime field; delta and gamma because they are similitudes, or because they
##  carry k-spaces to k-spaces.
##
##  The siblings of a degree mostly differ in the automorphisms, so each
##  permutation is kept with the points.
##
BindGlobal("PRIMGRP_ClassicalAutomorphism",function(act,aut)
  local cm,i,e,M,perm;
  i:=PositionProperty(act.auts,x->x[1] = aut);
  if i <> fail then
    return act.auts[i][2];
  fi;
  cm:=act.cm;
  e:=aut[2] mod cm.f;
  M:=act.delta^aut[1];
  if e <> 0 then
    M:=ImmutableMatrix(cm.F,List(M,r->List(r,x->x^(cm.p^e))));
  fi;
  if Length(aut) > 2 and aut[3] mod 2 = 1 then
    if act.gamma = fail then
      Error("PRIMGRP_ClassicalAutomorphism: no graph automorphism here");
    fi;
    M:=M*act.gamma;
  fi;

  perm:=PRIMGRP_ClassicalFrobenius(act)^e;
  if not IsOne(M) then
    perm:=perm*PRIMGRP_ClassicalMatrixPerm(act,M);
  fi;
  Add(act.auts,[Immutable(aut),perm]);
  return perm;
end);

#############################################################################
##
#F  PGClassicalVarietyGroup( <socle>, <variety>, <auts> ) . . . . the group
##
##  The group an entry's field 9 ["cl", <variety>, <auts>] asks for: the
##  socle given by field 8, acting on <variety> as in PRIMGRP_ClassicalVariety,
##  extended by the automorphisms in <auts>, each a list [i,j] or [i,j,k] for
##  delta^i phi^j gamma^k as in PRIMGRP_ClassicalAutomorphism.
##
##  The cosets of the socle T in its normaliser are those of the
##  delta^i phi^j gamma^k, so every group between the two is named this way.
##  Two lists name the same group exactly if they generate the same subgroup
##  modulo T.
##
BindGlobal("PGClassicalVarietyGroup",function(socle,variety,auts)
  local act;
  act:=PRIMGRP_ClassicalAction(socle,variety);
  return GroupWithGenerators(Concatenation(act.socle,
           List(auts,a->PRIMGRP_ClassicalAutomorphism(act,a))));
end);
