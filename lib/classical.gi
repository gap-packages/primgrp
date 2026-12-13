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
#F  PRIMGRP_ClassicalPair( <cm>, <u>, <v> ) . . . . the form on two vectors
#F  PRIMGRP_ClassicalNorm( <cm>, <v> )
#F  PRIMGRP_ClassicalPerp( <cm>, <W> )
#F  PRIMGRP_ClassicalFind( <cm>, <B>, <test> )
#F  PRIMGRP_ClassicalIsotropic( <cm>, <k> )
##
##  The form, linear in <u>: u J v^q for the unitary module, u J v^T for the
##  symplectic one, and for the orthogonal one the polarisation
##  Q(u+v) - Q(u) - Q(v) of its quadratic form Q.  The norm of <v> is
##  h(v,v), or Q(v), and zero for the symplectic module.  The perpendicular
##  space of the rows <W> is returned as a basis.
##
##  PRIMGRP_ClassicalFind returns a nonzero vector in the span of the rows
##  <B> that passes <test>.  It draws them from a random source of its own,
##  seeded the same way each time, and leaves GAP's global random state
##  alone.  Which vector it finds changes neither the points nor the cosets
##  they name.  PRIMGRP_ClassicalIsotropic grows a totally isotropic
##  k-space one vector at a time, each in the perpendicular space of the
##  last.
##
BindGlobal("PRIMGRP_ClassicalPair",function(cm,u,v)
  return u*cm.gram*List(v,cm.conj);
end);

BindGlobal("PRIMGRP_ClassicalNorm",function(cm,v)
  if cm.kind = "orthogonal" then
    return v*cm.form*v;
  elif cm.kind = "unitary" then
    return PRIMGRP_ClassicalPair(cm,v,v);
  fi;
  return Zero(cm.F);
end);

BindGlobal("PRIMGRP_ClassicalPerp",function(cm,W)
  if W = [] then
    return IdentityMat(cm.d,cm.F);
  fi;
  return NullspaceMat(TransposedMat(List(W,w->cm.gram*List(w,cm.conj))));
end);

BindGlobal("PRIMGRP_ClassicalFind",function(cm,B,test)
  local i,v;
  for i in [1..10000] do
    v:=List(B,b->Random(cm.rs,cm.F))*B;
    if not IsZero(v) and test(v) then
      return v;
    fi;
  od;
  Error("PRIMGRP_ClassicalFind: no such vector in 10000 tries");
end);

BindGlobal("PRIMGRP_ClassicalIsotropic",function(cm,k)
  local W;
  if cm.kind = "linear" then
    return IdentityMat(cm.d,cm.F){[1..k]};
  fi;
  W:=[];
  while Length(W) < k do
    Add(W,PRIMGRP_ClassicalFind(cm,PRIMGRP_ClassicalPerp(cm,W),
          v->IsZero(PRIMGRP_ClassicalNorm(cm,v))
             and RankMat(Concatenation(W,[v])) > Length(W)));
  od;
  return W;
end);

##  x is a nonzero square in GF(q), q odd
BindGlobal("PRIMGRP_IsSquare",function(x,q)
  return not IsZero(x) and IsOne(x^((q-1)/2));
end);

#############################################################################
##
#F  PRIMGRP_ClassicalDelta( <cm> ) . . . . . . the diagonal automorphism delta
##
##  In GU, the reflection x -> x + (l-1) h(x,v)/h(v,v) v in a nonisotropic v,
##  of determinant l = z^(1-q).  For Sp, the map multiplying a maximal totally
##  isotropic L by z and fixing a complement L' of the same kind; L' is grown
##  in the perpendicular space U^perp of its part U so far, outside
##  (L meet U^perp) + U, which keeps it totally isotropic and disjoint from L.
##  In SO(2n+1,q), the product of the reflections in a u with Q(u) a square
##  and a w with Q(w) not, whose spinor norm Q(u)Q(w) is not a square.
##
##  Whatever the form, the result is checked to be a similitude of it.
##
BindGlobal("PRIMGRP_ClassicalDelta",function(cm)
  local d,F,one,z,v,l,col,delta,L,U,P,S,u,w,refl,X,mu,i;
  d:=cm.d;
  F:=cm.F;
  one:=One(F);
  z:=cm.z;

  if cm.kind = "linear" then
    delta:=IdentityMat(d,F);
    delta[1][1]:=z;
    return delta;

  elif cm.kind = "unitary" then
    v:=PRIMGRP_ClassicalFind(cm,IdentityMat(d,F),
         v->not IsZero(PRIMGRP_ClassicalNorm(cm,v)));
    l:=z^(1-cm.q);
    col:=cm.gram*List(v,cm.conj);
    delta:=IdentityMat(d,F)
           +(l-1)/PRIMGRP_ClassicalNorm(cm,v)*TransposedMat([col])*[v];

  elif cm.kind = "symplectic" then
    L:=PRIMGRP_ClassicalIsotropic(cm,d/2);
    U:=[];
    while Length(U) < d/2 do
      P:=PRIMGRP_ClassicalPerp(cm,U);
      S:=Concatenation(SumIntersectionMat(L,P)[2],U);
      Add(U,First(P,x->RankMat(Concatenation(S,[x])) > Length(S)));
    od;
    P:=Concatenation(L,U);
    delta:=P^-1*DiagonalMat(Concatenation(List(L,x->z),List(U,x->one)))*P;

  else
    refl:=function(u)
      return IdentityMat(d,F)
             -TransposedMat([cm.gram*u])*[u]/PRIMGRP_ClassicalNorm(cm,u);
    end;
    u:=PRIMGRP_ClassicalFind(cm,IdentityMat(d,F),
         v->PRIMGRP_IsSquare(PRIMGRP_ClassicalNorm(cm,v),cm.Q));
    w:=PRIMGRP_ClassicalFind(cm,IdentityMat(d,F),
         v->not IsZero(PRIMGRP_ClassicalNorm(cm,v))
            and not PRIMGRP_IsSquare(PRIMGRP_ClassicalNorm(cm,v),cm.Q));
    delta:=refl(u)*refl(w);
  fi;

  X:=delta*cm.gram*TransposedMat(List(delta,r->List(r,cm.conj)));
  i:=PositionNonZero(cm.gram[1]);
  mu:=X[1][i]/cm.gram[1][i];
  if X <> mu*cm.gram then
    Error("PRIMGRP_ClassicalDelta: not a similitude of the form");
  fi;
  return delta;
end);

#############################################################################
##
#F  PRIMGRP_ClassicalModule( <socle> ) . . . . the natural module of a socle
#F  PRIMGRP_ClassicalModuleOf( <kind>, <M>, <q> )
##
##  <socle> is a socle type as field 8 stores it, such as ["2A",[3,8],1].
##  Return a record describing the quasisimple matrix group <M> whose image is
##  that socle: its generators, its form, and a diagonal automorphism delta.
##
##  Nothing is assumed about the shape of GAP's form.  The seeds and delta are
##  read off it, and delta is named by an invariant rather than a matrix: for
##  the L series diag(z,1,...,1), in GU any element of determinant z^(1-q),
##  for Sp a similitude of multiplier z, in SO(2n+1,q) an element of spinor
##  norm z.  Here z is the primitive root of the field of the module.  The one
##  requirement is that the form has its entries in the prime field, so that
##  x -> x^p on the coordinates preserves it.
##
##  For even q, Omega(2n+1,q) is Sp(2n,q) acting on the quotient by the
##  radical, and its singular subspaces are the totally isotropic ones there,
##  so type B in even characteristic is built from Sp.
##
BindGlobal("PRIMGRP_ClassicalModuleOf",function(kind,M,q)
  local F,cm,r;
  if kind = "unitary" then
    F:=GF(q^2);
  else
    F:=GF(q);
  fi;
  cm:=rec(kind:=kind, d:=DimensionOfMatrixGroup(M), F:=F, Q:=Size(F),
          q:=q, p:=Characteristic(F), f:=DegreeOverPrimeField(F),
          z:=PrimitiveRoot(F), gens:=GeneratorsOfGroup(M), conj:=IdFunc,
          rs:=RandomSource(IsMersenneTwister,1), frobdelta:=0);

  if kind = "unitary" then
    cm.form:=InvariantSesquilinearForm(M).matrix;
    cm.gram:=cm.form;
    cm.conj:=x->x^q;
  elif kind = "symplectic" then
    cm.form:=InvariantBilinearForm(M).matrix;
    cm.gram:=cm.form;
  elif kind = "orthogonal" then
    cm.form:=InvariantQuadraticForm(M).matrix;
    cm.gram:=cm.form+TransposedMat(cm.form);
  fi;

  if kind <> "linear" then
    if not ForAll(Flat(cm.form),x->x^cm.p = x) then
      Error("PRIMGRP_ClassicalModuleOf: the form of ",M,
            " has entries outside the prime field");
    fi;
    # For a Hermitian form with prime field entries, x -> x^p on the
    # coordinates lies in one of two classes modulo the inner and diagonal
    # automorphisms, which differ by an odd power of delta.  For even d and
    # odd p the determinant of the form modulo squares in GF(p) tells them
    # apart; for odd d a scalar multiple of the form joins them, and for p = 2
    # every phi delta^i is conjugate to phi.  The entries name the class of
    # an antidiagonal form, of determinant (-1)^(d(d-1)/2); for the other,
    # phi is taken times delta.
    if kind = "unitary" and cm.d mod 2 = 0 and cm.p mod 2 = 1 then
      r:=DeterminantMat(cm.form)*(-1)^(cm.d*(cm.d-1)/2);
      if not PRIMGRP_IsSquare(r,cm.p) then
        cm.frobdelta:=1;
      fi;
    fi;
  fi;

  cm.delta:=ImmutableMatrix(F,PRIMGRP_ClassicalDelta(cm));
  return cm;
end);

BindGlobal("PRIMGRP_ClassicalModule",function(socle)
  local ser,n,q;
  ser:=socle[1];
  n:=socle[2][1];
  q:=socle[2][2];
  if ser = "L" then
    return PRIMGRP_ClassicalModuleOf("linear",SL(n,q),q);
  elif ser = "2A" then
    return PRIMGRP_ClassicalModuleOf("unitary",SU(n+1,q),q);
  elif ser = "C" or (ser = "B" and q mod 2 = 0) then
    return PRIMGRP_ClassicalModuleOf("symplectic",Sp(2*n,q),q);
  elif ser = "B" then
    return PRIMGRP_ClassicalModuleOf("orthogonal",Omega(0,2*n+1,q),q);
  fi;
  Error("no classical module for socle series ",ser);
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
##  The perpendicular space of a nonsingular v in an orthogonal space of
##  dimension 2n+1 has discriminant disc(B)/B(v,v) modulo squares, B the
##  polarisation, and it is of type O^+ exactly if that is (-1)^n modulo
##  squares, as for n hyperbolic planes.  Since B(v,v) = 2Q(v), the type is
##  + exactly if (-1)^n disc(B) 2Q(v) is a square.
##
BindGlobal("PRIMGRP_ClassicalVariety",function(cm,variety)
  local d,n,F,one,k,rep,seed,gamma,sets,I,J,W,D,e;
  d:=cm.d;
  F:=cm.F;
  one:=One(F);
  gamma:=fail;

  if variety[1] = "spaces" then
    k:=variety[2];
    if not (1 <= k and 2*k <= d) then
      Error("PRIMGRP_ClassicalVariety: no ",k,"-spaces in dimension ",d);
    fi;
    rep:=g->PRIMGRP_ExteriorPower(g,k);
    W:=PRIMGRP_ClassicalIsotropic(cm,k);
    seed:=List(Combinations([1..d],k),I->DeterminantMat(W{[1..k]}{I}));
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
    rep:=IdFunc;
    seed:=PRIMGRP_ClassicalFind(cm,IdentityMat(d,F),
            v->not IsZero(PRIMGRP_ClassicalNorm(cm,v)));

  elif variety[1] = "nondegenerate" and variety[2] = 1
       and cm.kind = "orthogonal" and Length(variety) = 3
       and variety[3] in [1,-1] then
    rep:=IdFunc;
    n:=(d-1)/2;
    D:=DeterminantMat(cm.gram);
    e:=variety[3];
    seed:=PRIMGRP_ClassicalFind(cm,IdentityMat(d,F),
            v->not IsZero(PRIMGRP_ClassicalNorm(cm,v))
               and PRIMGRP_IsSquare((-1)^n*D*2*PRIMGRP_ClassicalNorm(cm,v),
                                    cm.Q) = (e = 1));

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

  return rec(rep:=rep, seed:=ImmutableVector(F,seed), gamma:=gamma);
end);

#############################################################################
##
#F  PRIMGRP_ClassicalKeyFunction( <F> ) . . . . . . . . . the key of a vector
##
##  Return the function v -> NumberFFVector(v,Size(<F>)) on vectors over <F>.
##  Compressed vectors, over at most 256 elements, have a kernel method.  The
##  library method for the others looks each coordinate up in
##  EnumeratorSorted(<F>), which in a fresh session takes 0.7 s to build for
##  GF(6561).  Here their digits, the positions of the coordinates among the
##  sorted elements of <F>, come from a table indexed by the discrete
##  logarithm.
##
BindGlobal("PRIMGRP_ClassicalKeyFunction",function(F)
  local Q,one,els,z,zero,digit,i;
  Q:=Size(F);
  one:=ImmutableVector(F,[One(F)]);
  if IsGF2VectorRep(one) or Is8BitVectorRep(one) then
    return v->NumberFFVector(v,Q);
  fi;

  els:=AsSSortedList(F);
  z:=PrimitiveRoot(F);
  digit:=[];
  for i in [1..Q] do
    if IsZero(els[i]) then
      zero:=i-1;
    else
      digit[LogFFE(els[i],z)+1]:=i-1;
    fi;
  od;

  return function(v)
    local k,x;
    k:=0;
    for x in v do
      if IsZero(x) then
        k:=k*Q+zero;
      else
        k:=k*Q+digit[LogFFE(x,z)+1];
      fi;
    od;
    return k;
  end;
end);

#############################################################################
##
#F  PRIMGRP_ClassicalAction( <socle>, <variety> ) . . . . the socle, on points
#F  PRIMGRP_ClassicalActionOn( <cm>, <variety> )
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
##  PRIMGRP_ClassicalAction keeps its last result: the siblings of a degree
##  share their points.
##
BindGlobal("PRIMGRP_ClassicalActionOn",function(cm,variety)
  local var,F,key,mats,rows,keys,known,imgs,first,last,front,
        i,v,k,n,pos,pts,gens,L,g,r;
  var:=PRIMGRP_ClassicalVariety(cm,variety);
  F:=cm.F;
  key:=PRIMGRP_ClassicalKeyFunction(F);
  mats:=List(cm.gens,g->ImmutableMatrix(F,var.rep(g)));

  v:=NormedRowVector(var.seed);
  rows:=[v];
  keys:=[key(v)];
  known:=[keys[1]];
  imgs:=List(mats,m->[]);
  first:=1;
  while first <= Length(rows) do
    last:=Length(rows);
    front:=ImmutableMatrix(F,rows{[first..last]});
    for i in [1..Length(mats)] do
      for v in front*mats[i] do
        v:=NormedRowVector(v);
        k:=key(v);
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

  r:=rec(cm:=cm, n:=n, key:=key, keys:=known, pts:=ImmutableMatrix(F,pts),
         socle:=gens, delta:=ImmutableMatrix(F,var.rep(cm.delta)),
         gamma:=var.gamma, frob:=fail, auts:=[], deltaperm:=fail,
         phiperm:=fail, gammaperm:=fail);
  if r.gamma <> fail then
    r.gamma:=ImmutableMatrix(F,r.gamma);
  fi;
  return r;
end);

BindGlobal("PRIMGRP_ClassicalLast", rec(key:=fail));

BindGlobal("PRIMGRP_ClassicalAction",function(socle,variety)
  local key;
  key:=[socle,variety];
  if PRIMGRP_ClassicalLast.key <> key then
    PRIMGRP_ClassicalLast.action:=
      PRIMGRP_ClassicalActionOn(PRIMGRP_ClassicalModule(socle),variety);
    PRIMGRP_ClassicalLast.key:=key;
  fi;
  return PRIMGRP_ClassicalLast.action;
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
  return PermList(List(act.pts*M,
    v->PRIMGRP_ClassicalPosition(act,act.key(NormedRowVector(v)))));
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
##  for <aut> = [i,j] or [i,j,k]: first delta^i, then phi^j, then gamma^k.
##  phi is x -> x^p on the coordinates, times delta where
##  PRIMGRP_ClassicalModuleOf finds the form in the other class.  delta, phi
##  and gamma are each computed once on the points, and so is each product:
##  the siblings of a degree mostly differ in the automorphisms.
##
BindGlobal("PRIMGRP_ClassicalAutomorphism",function(act,aut)
  local i,perm;
  i:=PositionProperty(act.auts,x->x[1] = aut);
  if i <> fail then
    return act.auts[i][2];
  fi;
  if act.deltaperm = fail then
    act.deltaperm:=PRIMGRP_ClassicalMatrixPerm(act,act.delta);
    act.phiperm:=PRIMGRP_ClassicalFrobenius(act)
                 *act.deltaperm^act.cm.frobdelta;
  fi;

  perm:=act.deltaperm^aut[1]*act.phiperm^aut[2];
  if Length(aut) > 2 and aut[3] mod 2 = 1 then
    if act.gamma = fail then
      Error("PRIMGRP_ClassicalAutomorphism: no graph automorphism here");
    fi;
    if act.gammaperm = fail then
      act.gammaperm:=PRIMGRP_ClassicalMatrixPerm(act,act.gamma);
    fi;
    perm:=perm*act.gammaperm;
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
