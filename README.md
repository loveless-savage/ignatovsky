# high-level structure
* `main` -- run first, then run one of the render pipelines
* `pipelines/` -- calculate fields, then render frames
  * `pipelines/fig[n]_xx.m` -- finalized render sequence
* `IgnatovskyIntegral` -- given probe points, find field vectors at those points based on mirror vectors
* `Singh` -- generate Singh-model fields
* `OAP` -- generate fields according to updated model, which can handle off-axis factors
* `FieldCrossMovie` -- given area of interest, render a sweeping cross-section scan through electromagnetic fields
* `FieldCrossRender` -- given a single slicing plane, render fields
* `PhaseColor` -- colormap for complex phase
* `rot` -- given an array of field vectors, express each in a rotated basis
* `mirror` -- generate a grid of points on the mirror, offset to rotated centerpoint
* `pvec` -- mirror fields given coordinates on the parabola

