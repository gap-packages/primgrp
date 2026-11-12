#############################################################################
##
##  This file is part of the PrimGrp package for GAP.
##
##  Copyright of PrimGrp belongs to its developers; see the manual,
##  PackageInfo.g and the git log for details.
##
##  SPDX-License-Identifier: GPL-2.0-or-later
##
##  Describe the entries with socle of type L, 2A, B or C that are stored as
##  generators, as ["cl", <variety>, <auts>] (see lib/classical.gi).
##
##      gap -q -b -A --quitonbreak -l "ROOT;" \
##          -c 'conv_dir:="data";; conv_degrees:=[3240,3648];;' \
##          dev/convert-classical.g
##
##  For each degree and socle T it builds every candidate: each variety of T
##  with that many points, and on it one group for each class of subgroups of
##  A/T, A the group of all delta^i phi^j gamma^k.  The proof that candidate
##  and entry are conjugate in Sym(n) is by counting:
##
##    1. every candidate is primitive, with socle T;
##    2. the candidates' invariants are pairwise distinct, so no two are
##       conjugate;
##    3. there are as many candidates as entries of the degree with socle T,
##       stored as generators or not.
##
##  The library holds every primitive group of the degree once up to
##  conjugacy, so the candidates are its entries with socle T, and an
##  invariant matching one candidate only says which.  The invariants are the
##  order and the suborbits, and where those tie, the orbits and the abelian
##  invariants of a two-point stabiliser for each suborbit.  A socle where any
##  step fails is printed and left as it is.
##
LoadPackage("primgrp");
SetInfoLevel(InfoWarning, 0);
SizeScreen([4096,]);

CL_Compact := function(o)
  if IsStringRep(o) then
    return ViewString(o);
  fi;
  if IsList(o) then
    return Concatenation("[", JoinStringsWithSeparator(
             List(o, CL_Compact), ","), "]");
  fi;
  return String(o);
end;

CL_Ms := t -> Int((NanosecondsSinceEpoch() - t) / 1000000);

CL_Log := rec(converted := [], refused := []);

##  The varieties of PRIMGRP_ClassicalVariety for <socle> with <deg> points.
CL_Varieties := function(socle, deg)
  local ser, n, q, d, k, e, iso, out;
  ser := socle[1];
  n := socle[2][1];
  q := socle[2][2];
  out := [];
  if ser = "L" then
    d := n;
    for k in [1..QuoInt(d, 2)] do
      if PRIMGRP_GaussianBinomial(d, k, q) = deg then
        Add(out, ["spaces", k]);
      fi;
    od;
    if d = 2 and q*(q-1)/2 = deg then
      Add(out, ["quadratics"]);
    fi;
  elif ser = "2A" then
    d := n + 1;
    for k in [1..QuoInt(d, 2)] do
      if Product([0..k-1], i -> (q^(d-2*i) - (-1)^(d-2*i))
                 * (q^(d-2*i-1) - (-1)^(d-2*i-1)) / (q^(2*i+2) - 1)) = deg then
        Add(out, ["spaces", k]);
      fi;
    od;
    iso := (q^d - (-1)^d) * (q^(d-1) - (-1)^(d-1)) / (q^2 - 1);
    if (q^(2*d) - 1) / (q^2 - 1) - iso = deg then
      Add(out, ["nondegenerate", 1]);
    fi;
  elif ser in ["B", "C"] then
    # Sp(4,2^f) has a graph automorphism taking points to lines; both would
    # give the same groups, so only the points are candidates
    for k in [1..n] do
      if (k = 1 or not (n = 2 and q mod 2 = 0))
         and Product([0..k-1], i -> (q^(2*(n-i)) - 1) / (q^(i+1) - 1)) = deg then
        Add(out, ["spaces", k]);
      fi;
    od;
    if ser = "B" and q mod 2 = 1 then
      for e in [1, -1] do
        if q^n * (q^n + e) / 2 = deg then
          Add(out, ["nondegenerate", 1, e]);
        fi;
      od;
    fi;
  fi;
  return out;
end;

##  The order of the simple group of <socle>, from its matrix group.
CL_SocleOrder := function(socle)
  local ser, n, q;
  ser := socle[1];
  n := socle[2][1];
  q := socle[2][2];
  if ser = "L" then
    return PGPslOrder(n, q);
  elif ser = "2A" then
    return Size(SU(n+1, q)) / Gcd(n+1, q+1);
  elif ser = "C" or (ser = "B" and q mod 2 = 0) then
    return Size(Sp(2*n, q)) / Gcd(2, q-1);
  else
    return Size(Omega(0, 2*n+1, q));
  fi;
end;

CL_Suborbits := g -> Set(Collected(OrbitLengthsDomain(Stabilizer(g, 1),
                                     [2..NrMovedPoints(g)])));

##  For each orbit of a point stabiliser on the other points, one point x of
##  it and the stabiliser of both: its orbit lengths and abelian invariants.
##  The three-point key goes one point further, for each orbit of that
##  two-point stabiliser.
CL_TwoPointKey := function(g)
  local n, s, key, o, s2;
  n := NrMovedPoints(g);
  s := Stabilizer(g, 1);
  key := [];
  for o in Filtered(Orbits(s, [1..n]), o -> Length(o) > 1) do
    s2 := Stabilizer(s, o[1]);
    Add(key, [Length(o), Collected(List(Orbits(s2, [1..n]), Length)),
              AbelianInvariants(s2)]);
  od;
  Sort(key);
  return key;
end;

CL_ThreePointKey := function(g)
  local n, s, key, o, s2, o2, s3;
  n := NrMovedPoints(g);
  s := Stabilizer(g, 1);
  key := [];
  for o in Filtered(Orbits(s, [1..n]), o -> Length(o) > 1) do
    s2 := Stabilizer(s, o[1]);
    for o2 in Filtered(Orbits(s2, [1..n]), o2 -> Length(o2) > 1) do
      s3 := Stabilizer(s2, o2[1]);
      Add(key, [Length(o), Length(o2),
                Collected(List(Orbits(s3, [1..n]), Length)),
                AbelianInvariants(s3)]);
    od;
  od;
  Sort(key);
  return key;
end;

##  Extend by <f> the keys of the candidates that tie, and of the entries
##  whose key equals one of those.
CL_Refine := function(deg, cands, ents, f)
  local keys, tied, c, e;
  keys := List(cands, c -> Immutable(c.key));
  tied := Filtered(Set(keys), k -> Number(keys, x -> x = k) > 1);
  for c in cands do
    if c.key in tied then
      Add(c.key, f(c.group));
    fi;
  od;
  for e in ents do
    if e.key in tied then
      Add(e.key, f(PrimitiveGroup(deg, e.nr)));
    fi;
  od;
end;

##  The candidates on one variety: a record per class of subgroups of A/T,
##  with the shortest list of automorphisms that gives a conjugate of it.
CL_Candidates := function(socle, variety, deg)
  local act, sizeT, T, full, A, hom, Q, ordd, ordf, labels, imgs, i, j, k,
        ks, classes, out, S, gens, found, m, c, U, g;
  act := PRIMGRP_ClassicalAction(socle, variety);
  if act.n <> deg then
    Error("variety ", variety, " of ", socle, " has ", act.n,
          " points, not ", deg);
  fi;
  sizeT := CL_SocleOrder(socle);
  T := GroupWithGenerators(act.socle);
  SetSize(T, sizeT);

  if act.gamma = fail then
    ks := [0];
    full := [[1,0],[0,1]];
  else
    ks := [0,1];
    full := [[1,0],[0,1],[0,0,1]];
  fi;
  A := GroupWithGenerators(Concatenation(act.socle,
         List(full, a -> PRIMGRP_ClassicalAutomorphism(act, a))));
  hom := FactorCosetAction(A, T);
  Q := ImagesSource(hom);
  SetSize(A, sizeT * Size(Q));

  ordd := Order(Image(hom, PRIMGRP_ClassicalAutomorphism(act, [1,0])));
  ordf := act.cm.f;
  labels := [];
  for k in ks do
    for j in [0..ordf-1] do
      for i in [0..ordd-1] do
        if [i,j,k] <> [0,0,0] then
          if k = 0 then
            Add(labels, [i,j]);
          else
            Add(labels, [i,j,k]);
          fi;
        fi;
      od;
    od;
  od;
  imgs := List(labels, a -> Image(hom, PRIMGRP_ClassicalAutomorphism(act, a)));
  if Size(Q) <> Length(Set(imgs)) + 1 or One(Q) in imgs then
    Error("the automorphisms of ", socle, " on ", variety,
          " do not name the cosets of the socle");
  fi;

  classes := List(ConjugacyClassesSubgroups(Q), Representative);
  out := [];
  for S in classes do
    found := fail;
    m := 0;
    while found = fail do
      for c in Combinations([1..Length(labels)], m) do
        U := Subgroup(Q, imgs{c});
        if Size(U) = Size(S) and IsConjugate(Q, U, S) then
          found := labels{c};
          break;
        fi;
      od;
      m := m + 1;
    od;
    g := GroupWithGenerators(Concatenation(act.socle,
           List(found, a -> PRIMGRP_ClassicalAutomorphism(act, a))));
    SetSize(g, sizeT * Size(S));
    Add(out, rec(variety := variety, auts := found, size := Size(g),
                 group := g));
  od;
  return out;
end;

##  Name the candidates by PrimitiveIdentification instead of by counting.
CL_Identify := function(deg, socle, ents, cands, t)
  local out, ids, c, e, i;
  ids := List(cands, c -> PrimitiveIdentification(c.group));
  if not IsDuplicateFreeList(ids) then
    Add(CL_Log.refused, [deg, socle, "two candidates identified alike"]);
    return fail;
  fi;
  out := [];
  for e in ents do
    i := Position(ids, e.nr);
    if i = fail or not ForAll(e.entry[9], IsPerm) then
      continue;
    fi;
    Add(out, [e.nr, ["cl", cands[i].variety, cands[i].auts]]);
  od;
  Print("DEGREE ", deg, " ", socle, ": ", Length(cands), " candidates on ",
        Set(List(cands, c -> c.variety)), " identified among ",
        Length(ents), " entries, ", Length(out), " to describe, ",
        CL_Ms(t), " ms\n");
  return out;
end;

##  Describe the entries of <deg> with <socle>; return a list of pairs
##  [nr, field 9] for those stored as generators, or fail.
CL_DescribeSocle := function(deg, socle)
  local t, nrs, ents, cands, v, c, e, keys, ekeys, out;
  t := NanosecondsSinceEpoch();
  nrs := Filtered([1..NrPrimitiveGroups(deg)],
                  i -> PRIMGrp(deg, i)[8] = socle);
  ents := List(nrs, i -> rec(nr := i, entry := PRIMGrp(deg, i)));
  cands := [];
  for v in CL_Varieties(socle, deg) do
    Append(cands, CL_Candidates(socle, v, deg));
  od;

  if cands = [] then
    return [];
  fi;

  # 1. primitive, so in the library, and with socle T by construction
  cands := Filtered(cands, c -> IsPrimitive(c.group, [1..deg]));
  # Below 4096 the library identifies a group itself, which also copes with
  # other actions of T of the same degree, such as U(3,3) on orthonormal
  # frames beside its nonisotropic points at degree 63.
  if Length(cands) <> Length(ents) and deg < 4096 then
    return CL_Identify(deg, socle, ents, cands, t);
  fi;
  # 3. as many as the library has
  if Length(cands) <> Length(ents) then
    Add(CL_Log.refused, [deg, socle, Concatenation(String(Length(cands)),
        " primitive candidates, ", String(Length(ents)), " entries")]);
    return fail;
  fi;

  # 2. distinct invariants, refined only where they tie
  for c in cands do
    c.key := [c.size, CL_Suborbits(c.group)];
  od;
  for e in ents do
    e.key := [e.entry[2], Set(e.entry[5])];
  od;
  CL_Refine(deg, cands, ents, CL_TwoPointKey);
  CL_Refine(deg, cands, ents, CL_ThreePointKey);
  keys := List(cands, c -> c.key);
  ekeys := List(ents, e -> e.key);
  if Length(Set(keys)) < Length(keys) then
    Add(CL_Log.refused, [deg, socle, "candidates not separated"]);
    return fail;
  fi;
  if Set(keys) <> Set(ekeys) then
    Add(CL_Log.refused, [deg, socle, "invariants of entries and candidates differ"]);
    return fail;
  fi;

  # 4. each entry stored as generators gets its candidate
  out := [];
  for e in ents do
    if not ForAll(e.entry[9], IsPerm) then
      continue;
    fi;
    c := cands[Position(keys, e.key)];
    Add(out, [e.nr, ["cl", c.variety, c.auts]]);
  od;
  Print("DEGREE ", deg, " ", socle, ": ", Length(cands), " candidates on ",
        Set(List(cands, c -> c.variety)), ", ", Length(out),
        " to describe, ", CL_Ms(t), " ms\n");
  return out;
end;

##  The socles of <deg> worth a look: some entry with that socle still holds
##  generators.
CL_Socles := function(deg)
  local out, i, e;
  out := [];
  for i in [1..NrPrimitiveGroups(deg)] do
    e := PRIMGrp(deg, i);
    if e[4] = "2" and IsList(e[8]) and Length(e[8]) = 3 and e[8][3] = 1
       and e[8][1] in ["L", "2A", "B", "C"] and IsList(e[8][2])
       and IsList(e[9]) and Length(e[9]) > 0 and ForAll(e[9], IsPerm) then
      AddSet(out, e[8]);
    fi;
  od;
  return out;
end;

##  Replace field 9 of the given entries in the data file holding <deg>.
CL_Rewrite := function(deg, descs)
  local path, lines, start, d, line, e, new, i;
  path := Concatenation(conv_dir, "/gps", String(PRIMINDX[deg]), ".g");
  lines := SplitString(StringFile(path), "\n");
  start := Position(lines, Concatenation("PRIMGRP[", String(deg), "]:=["));
  for d in descs do
    i := start + d[1];
    line := lines[i];
    e := EvalString(line{[1..Length(line)-1]});
    Assert(0, e[1] = d[1] and ForAll(e[9], IsPerm));
    new := Concatenation(CL_Compact(Concatenation(e{[1..8]}, [d[2]])), ",");
    Assert(0, EvalString(new{[1..Length(new)-1]}){[1..8]} = e{[1..8]});
    lines[i] := new;
    Add(CL_Log.converted, [deg, d[1], d[2]]);
  od;
  FileString(path, Concatenation(JoinStringsWithSeparator(lines, "\n"), "\n"));
end;

CL_ConvertAll := function()
  local deg, socle, descs, d, r;
  for deg in conv_degrees do
    descs := [];
    for socle in CL_Socles(deg) do
      # an error in one socle is reported, and the others still run
      # (--quitonbreak would end the run in spite of the catch)
      BreakOnError := false;
      d := CALL_WITH_CATCH(CL_DescribeSocle, [deg, socle]);
      BreakOnError := true;
      if d[1] = false then
        Add(CL_Log.refused, [deg, socle, "error"]);
      elif d[2] <> fail then
        Append(descs, d[2]);
      fi;
    od;
    if descs <> [] then
      CL_Rewrite(deg, descs);
    fi;
    Unbind(PRIMGRP[deg]);
  od;
  for r in CL_Log.converted do
    Print("  ", r[1], "/", r[2], "  ", CL_Compact(r[3]), "\n");
  od;
  for r in CL_Log.refused do
    Print("REFUSED ", r[1], " ", r[2], ": ", r[3], "\n");
  od;
  Print("CONVERTED ", Length(CL_Log.converted), " entries, refused ",
        Length(CL_Log.refused), " socles\n");
end;

CL_ConvertAll();
QUIT;
