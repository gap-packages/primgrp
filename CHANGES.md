# CHANGES to the 'primgrp' GAP package

## 5.0.1 (2026-12-11)

  - Drop the space after commas in group names, so e.g. `PSL(2, 25).2_3`
    is now `PSL(2,25).2_3`, as `PGL(2,25)` already was; this renames 2149
    groups
  - Add `data/primid.g`, cycle types that tell library groups apart, which
    `PrimitiveIdentification` uses to rule out candidates, and
    `dev/primid-invariants.g`, which computes it
  - Speed up `PrimitiveIdentification` for product actions, which it now
    identifies inside Sym(m) wr Sym(k), and find the orders of product
    actions and of Alt(m) and Sym(m) on pairs without Schreier-Sims on all
    points
  - Speed up `PrimitiveIdentification` for affine groups, which it now
    tells apart by their point stabilisers and natural modules.  With the
    changes above and those for Alt(n), Sym(n) and solvable groups in
    5.0.0, of the 54334 library groups of degree up to 8191, all are
    identified in under 16 s and all but 3121 in under a second.  Before,
    it could run for hours or exhaust memory, as for some affine groups of
    degree 625 and product actions with socle Alt(13)^3

## 5.0.0 (2026-12-10)

### Breaking changes

  - Remove the irreducible solvable matrix groups, i.e. the functions
    `IrreducibleSolvableGroup`, `IrreducibleSolvableGroupMS`,
    `NumberIrreducibleSolvableGroups` (and its synonym
    `NrIrreducibleSolvableGroups`), `AllIrreducibleSolvableGroups`,
    `OneIrreducibleSolvableGroup`, the variable
    `PrimitiveIndexIrreducibleSolvableGroup`, and the declarations of
    `MinimalBlockDimension`, `IsPrimitiveMatrixGroup`,
    `IsLinearlyPrimitive` and `DegreeOfMatrixGroup`.
    The `irredsol` package covers the same groups over a wider range of
    dimensions and fields; use it instead:

    | removed | replacement in `irredsol` |
    | --- | --- |
    | `IrreducibleSolvableGroupMS(n,p,k)` | `IrreducibleSolubleMatrixGroup(n,q,d,k)` |
    | `NumberIrreducibleSolvableGroups(n,p)` | `Sum(DivisorsInt(n), d -> Length(IndicesIrreducibleSolubleMatrixGroups(n,p,d)))` |
    | `AllIrreducibleSolvableGroups(...)` | `AllIrreducibleSolubleMatrixGroups(...)` |
    | `OneIrreducibleSolvableGroup(...)` | `OneIrreducibleSolubleMatrixGroup(...)` |
    | `PrimitiveIndexIrreducibleSolvableGroup[d][i]` | `PrimitivePermGroupIrreducibleMatrixGroup(G)` |
    | `Characteristic, p` as a condition | `Field, GF(p)` |
    | `IsLinearlyPrimitive` | `IsPrimitiveMatrixGroup` |

    `Dimension`, `DimensionOfMatrixGroup`, `DegreeOfMatrixGroup`, `Size`,
    `Order`, `MinimalBlockDimension` and `IsPrimitiveMatrixGroup` keep
    their meaning as conditions, and `irredsol` declares the latter two
    itself.  But `irredsol` needs the field of the groups to be given, so
    `Characteristic` no longer suffices to delimit a search.

    Access by index does **not** carry over: `irredsol` numbers the groups
    in `GL(n,q)` by trace field and splitting field degree `d`, so a given
    `k` denotes a different group there and raises no error.

  - Require GAP 4.16.1: earlier releases ship `irredsol` 1.4.4 or older,
    which relies on primgrp to declare `MinimalBlockDimension` and
    `IsLinearlyPrimitive` and fails to load without them
  - For 1444 groups of degree below 4096, `PrimitiveGroup(n, nr)` returns
    other generators than in 4.0.3; the numbering is unchanged.  729 of
    them generate the same group as before, the other 715 a conjugate of
    it in the symmetric group.  Affected are the groups now stored in
    compact form: product actions, actions on k-subsets and k-subspaces,
    and projective groups on points.  Code and tests that rely on
    particular generators or points, as for PrimitiveGroup(36,16), need
    adjusting
  - For degree 4096 to 8191, `PrimitiveGroup(n, nr)` may return a conjugate
    in the symmetric group of the group with that number in the separately
    distributed data set; the numbering is unchanged, and 8869 groups that
    had no name now have one

### New features

  - Ship the primitive groups of degree 4096 to 8191 with the package, so
    they need no separate download; `PrimitiveGroupsAvailable` now returns
    `true` for every degree below 8192

### Improvements

  - Speed up `PrimitiveIdentification` for Alt(n) and Sym(n), which it now
    recognises before testing primitivity, and for solvable groups, whose
    order it now takes from a pcgs instead of Schreier-Sims
  - Speed up `AllPrimitiveGroups` and friends by deriving a degree
    restriction from every `Size` and `Order` argument
  - Add `IsAlmostSimpleGroup` to the properties for which
    `AllPrimitiveGroups` and `OnePrimitiveGroup` need not compute the values
  - Refuse invalid arguments to `PrimitiveGroup`, `NrPrimitiveGroups`,
    `PrimitiveIdentification` and the selection functions with an error
    naming the argument; before, most such calls failed inside a list
    access, and `AllPrimitiveGroups` returned `[]` for a string as degree
  - Many improvements made in the manual

### Bug fixes

  - Fix `AllPrimitiveGroups` and friends to honour every `NrMovedPoints`
    argument, not just the first one
  - Fix `ShallowCopy` and `List` for `PrimitiveGroupsIterator`
  - Fix the dimension in the names of PrimitiveGroup(1057,1) and (1057,2)
  - Fix 29 socle types recorded with a rank one too high
  - Fix the corrupted name of PrimitiveGroup(625,657)
  - Fix socle type series for unitary groups

### Other

  - Add Max Horn as a maintainer
  - Minor janitorial changes

## 4.0.3 (2026-07-28)

  - Drop spurious dependency on GAPDoc
  - Minor janitorial changes

## 4.0.2 (2025-12-26)

  - Identical to previous release, except the manual was rebuilt to fix
    broken links (caused by a tooling error)

## 4.0.1 (2025-09-24)

  - Add `PrimitiveGroupsAvailable` to the manual (it has been around
    for a long time but we forgot to link it up there)
  - Fix `PrimitiveGroupsAvailable` for degree 4096 to 8191 to return `false`
    if the extra data set is not installed

## 4.0.0 (2024-12-06)

  - Add support for the primitive groups of degree 4096 to 8191; these
    must be downloaded separately, see README.md for details
  - Add Jesse Lansdown as package author
  - Stop using `InstallValue`

## 3.4.3 (2022-12-10)

  - Fix inconsistencies in `COHORTS_PRIMITIVE_GROUPS` in degrees 1550 and 1575
  - Fix socle type for natural An/Sn in degree >= 2500
  - Ship data files compressed to save disk space
  - Update some links
  - Minor janitorial changes

## 3.4.2 (2022-05-03)

  - Unify notation for names that involve Mathieu groups to use
    M(n), instead of a mix of M(n) and M_n
  - Fix the name of PrimitiveGroup(81,103) [Reported by Andries Brouwer]
  - Fix the names of PrimitiveGroup(i,j) for (i,j) in
    { (100,14), (121,38), (289,35) }
  - Rename PrimitiveGroup(960,7) from OPlus(8, 2) to O+(8, 2)
    to be consistent with all other groups related to O+ or O-
  - Fix names of PrimitiveGroup(1600,i) for i in [17..19]
  - Fix PrimitiveGroup(1140,2) wrongly named Sym(40) instead of Sym(20)

## 3.4.1 (2020-05-05)

  - Fix name of PrimitiveGroup(625,672);

## 3.4.0 (2019-12-03)

  - Fix the names of PrimitiveGroup(125,17) and PrimitiveGroup(81,125)
  - Improve performance of PrimitiveIdentification
  - Minor janitorial changes

## 3.3.2 (2018-10-27)

  - Use consistent names for the Tits group 2F(4,2)' and for the Ree group
    containing it

## 3.3.1 (2018-02-17)

  - Extend the test suite
  - Minor janitorial changes

## 3.3.0 (2017-12-10)

  - Fix ONanScottType for certain groups of degree 3600
  - Minor janitorial changes

## 3.2.0 (2017-11-11)

  - Document AllPrimitiveGroups and OnePrimitiveGroup
  - Extend the test suite

## 3.1.2 (2017-09-08)

  - Minor janitorial changes

## 3.1.1 (2017-09-01)

  - Add documentation for functions on irreducible solvable matrix groups to the manual

## 3.1.0 (2017-08-31)

  - Initial release as a standalone package
