# Mathematical derivations

Notation: $x\in[0,1]^n$ is the material fraction of each pixel inside the disc, $b\in\mathbb{R}^m$ the measured
path lengths in mm, $A\in\mathbb{R}^{m\times n}$ the projector, $\theta$ the view angle, $h$ the pixel width.

## 1. Forward model

At view $\theta$ the source sits at $S=d_{SO}(\sin\theta,-\cos\theta)$ and detector cell $s$ at
$D=(d_{SD}-d_{SO})(-\sin\theta,\cos\theta)+s(\cos\theta,\sin\theta)$. The ideal measurement is

$$ b(\theta,s)=\int_0^1 x\big(S+t(D-S)\big)\,\lVert D-S\rVert\,dt . $$

Joseph's method samples the ray once per grid line of its driving axis. If $|D_y-S_y|\ge|D_x-S_x|$ the ray crosses each
row once, the step length is $h\,\lVert D-S\rVert/|D_y-S_y|$, and the value at the crossing is interpolated linearly between
the two nearest pixel centres. Every ray therefore has at most $2N$ non-zero weights. `buildProjector.m` stores them in
a sparse matrix, so the adjoint used by the solver is the exact transpose of the forward operator.

## 2. What a limited arc can show

A line integral is sensitive to a jump across a curve only where the line is tangent to it. In microlocal terms, a
singularity of $x$ at a point with normal direction $\nu$ produces a singularity in the data only if a measured line passes
through the point perpendicular to $\nu$ (Quinto, 1993). The central ray at view $\theta$ has direction $\theta+90^\circ$, so
its perpendicular is $\theta$. For an arc $[\theta_1,\theta_2]$ and a disc of radius $R$ the visible normals are

$$ \nu \in [\theta_1-\beta,\ \theta_2+\beta] \pmod{180^\circ},\qquad \beta=\arctan(R/d_{SO})\approx 4.9^\circ . $$

A 30 degree arc shows about 40 of 180 degrees of edge orientation. Edges outside this set can still be implied by the
prior, but the data do not fix them. `s06_illposedness.m` measures the same effect in the singular values, and
`s07_visibility.m` measures it in the reconstructions.

## 3. Beam hardening

For a homogeneous object and a spectrum $w(E)$ the log-attenuation is $p(L)=-\log\int w(E)e^{-\mu(E)L}\,dE$. Differentiating,

$$ p'(L)=\langle\mu\rangle_L>0,\qquad p''(L)=-\operatorname{Var}_L(\mu)\le 0 , $$

where the mean and variance use the spectrum transmitted through depth $L$. So $p$ is increasing and concave, and its
inverse $L(p)$ is increasing and convex. The inverse is modelled as $L(p)=\sum_{k=1}^{4}c_kp^k$ with $c_k\ge0$, which
is increasing and convex for $p\ge0$ by construction.

The solid disc gives calibration pairs, but its exact position and radius are unknown too. All of them are estimated by

$$ \min_{c,R}\ \min_{c_k\ge0}\ \sum_i\Big(\textstyle\sum_k c_kp_i^k-L_i(c,R)\Big)^2 . $$

The inner problem is non-negative least squares. Replacing the data matrix by its $5\times5$ triangular QR factor leaves
the minimiser unchanged and makes each evaluation cheap. This is variable projection (Golub and Pereyra, 1973): the
outer search has three unknowns.

## 4. The disc from its shadow

A ray from $S$ with unit normal $n$ is tangent to the disc with centre $c$ and radius $R$ when $n^\top c\mp R=n^\top S$. Each
view supplies two tangent rays, one per shadow edge, so $V$ views give $2V$ equations that are **linear** in $(c_x,c_y,R)$.

Edge positions are found to sub-cell accuracy. At distance $\delta$ inside the tangent the chord is
$L=2\sqrt{2R\delta-\delta^2}$, so $L^2\approx8R\delta$ is linear in the detector coordinate, and its zero is extrapolated from
a short straight-line fit. On a short arc $R$ and the component of $c$ along the beam are correlated, so the calibrated radius
enters as a soft constraint $\sqrt{w_R}\,(R-R_0)=0$. Three passes with a $4\sigma$ rejection rule remove outliers.

## 5. Reconstruction

$$ \min_{x\in[0,1]^n}\ \tfrac12\lVert W^{1/2}(Ax-b)\rVert_2^2+\lambda\sum_i\big\lVert\operatorname{diag}(\sqrt{r},1/\sqrt{r})\,Q_\phi(\nabla x)_i\big\rVert_2+\gamma\sum_ix_i(1-x_i) $$

* $Q_\phi$ rotates the gradient so that its first component runs along the central ray. The ratio $r$ sets how strongly a jump
  along the beam is penalised compared with a jump across it.
* $W$ is either the identity or the photon-statistics weight. For $N$ counts, $\operatorname{Var}(-\log N)\approx1/N\propto e^{p}$, so
  the statistical weight is $e^{-p}$.
* The last term is zero for $x_i\in\{0,1\}$ and largest at $1/2$.
* Pixels outside the fitted disc are air. They are removed from the unknowns.

### Convex part

With $K$ the scaled gradient, the problem without the last term is the saddle point

$$ \min_{x\in[0,1]^n}\max_{p,\ \lVert q_i\rVert\le1}\ \langle Ax-b,p\rangle-\tfrac12\lVert p\rVert^2+\langle Kx,q\rangle , $$

which the primal-dual hybrid gradient method solves with closed-form steps:

$$ \begin{aligned}
p&\leftarrow\frac{p+\Sigma_A(A\bar x-b)}{1+\Sigma_A},\qquad q_i\leftarrow\frac{q_i+\sigma_i(K\bar x)_i}{\max(1,\lVert q_i+\sigma_i(K\bar x)_i\rVert)},\\
x^+&=\Pi_{[0,1]}\big(x-T(A^\top p+K^\top q)\big),\qquad \bar x=2x^+-x .
\end{aligned} $$

The step sizes are diagonal, $\sigma_i=1/\sum_j|M_{ij}|$ and $\tau_j=1/\sum_i|M_{ij}|$ for the stacked operator $M=(A;K)$. Then
$\lVert\Sigma^{1/2}MT^{1/2}\rVert\le1$ and convergence follows without estimating an operator norm (Pock and Chambolle, 2011). Both
components of a gradient vector share one step so that the projection onto the unit ball stays exact.

### Concave part

$\gamma x(1-x)$ is concave, so it lies below its tangent: $x(1-x)\le x_k(1-x_k)+(1-2x_k)(x-x_k)$. Replacing it by the tangent
gives a convex upper bound that touches the objective at $x_k$. Minimising the bound cannot increase the objective, so the outer
iteration is a descent method. In practice it adds the constant vector $\gamma(1-2x_k)$ to the gradient step above. Pixels above one half are pushed
towards 1 and the rest towards 0. The weight $\gamma$ is raised in stages, starting from the convex solution, because a large
value at the start would freeze early mistakes.

## 6. Scaling the weights

The data term is a sum over rays and grows with the number of views. TV grows like $1/h$ and the pixel sum like $1/h^2$. The code
uses $\lambda=\lambda_0Vh$ and $\gamma=\gamma_0Vh^2$, where $V$ counts views at the native detector pitch. The same
$(\lambda_0,\gamma_0)$ then applies to every arc, view step, binning factor and grid, so one setting serves all seven
difficulty levels and both levels of the coarse-to-fine scheme.

## 7. Score

For binary images the challenge uses the Matthews correlation coefficient

$$ \mathrm{MCC}=\frac{TP\cdot TN-FP\cdot FN}{\sqrt{(TP+FP)(TP+FN)(TN+FP)(TN+FN)}}, $$

which is 1 for a perfect match, 0 for a random one and is not inflated by the large empty background. A level score is the sum over its three phantoms.
