classdef TestReconstruction < matlab.unittest.TestCase
    %TESTRECONSTRUCTION Unit tests on problems with known answers.
    %   None of these tests needs the measured data.
    properties
        g
        gFull
    end
    methods (TestClassSetup)
        function paths(tc)
            r = fileparts(fileparts(mfilename('fullpath')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(r,'src')));
        end
    end
    methods (TestMethodSetup)
        function geometry(tc)
            p = struct('distanceSourceOrigin',410.66,'distanceSourceDetector',553.74, ...
                       'numDetectorsPost',560,'pixelSizePost',0.2,'angles',0:2:60);
            ct.parameters = p; tc.g = fanGeometry(ct, 128);
            ct.parameters.angles = 0:1:359; tc.gFull = fanGeometry(ct, 128);
        end
    end
    methods (Test)
        function projectorMatchesDiscChords(tc)
            c = [3 -4]; R = 30; ct = tc.g;
            % supersampled disc removes the staircase error of the pixel grid
            f = softDisc(ct, c, R);
            L = reshape(discChords(ct, c, R), [], 1);
            e = buildProjector(ct)*f(:) - L; in = L > 15;
            % rays closer to a tangent change by several mm within one pixel
            tc.verifyLessThan(rms(e(in)), 0.08);        % mm, chords reach 60 mm
            tc.verifyLessThan(abs(mean(e)), 0.02);
        end
        function rowSumsAreRayLengths(tc)
            A = buildProjector(tc.g); k = 1; mid = tc.g.nDet/2;
            [S, D] = rayEndpoints(tc.g, k); d = D(mid,:) - S;
            expected = tc.g.N*tc.g.dx * norm(d)/max(abs(d));
            tc.verifyEqual(full(sum(A(mid,:))), expected, 'RelTol', 0.01);
        end
        function maskedProjectorIsSubmatrix(tc)
            m = discMask(tc.g, [0 0], 20); A = buildProjector(tc.g);
            tc.verifyEqual(buildProjector(tc.g, m), A(:, m(:)), 'AbsTol', 1e-12);
        end
        function fbpRecoversAttenuation(tc)
            c = [2 1]; b = 0.04*discChords(tc.gFull, c, 35);
            u = fbpFan(b, tc.gFull);
            tc.verifyEqual(mean(u(discMask(tc.gFull, c, 30))), 0.04, 'RelTol', 0.01);
        end
        function discFitIsExactOnCleanData(tc)
            [c, R] = fitDiscFromSinogram(discChords(tc.g, [2 -1.5], 35), tc.g, 35, 0);
            tc.verifyEqual(c, [2 -1.5], 'AbsTol', 0.02);
            tc.verifyEqual(R, 35, 'AbsTol', 0.1);
        end
        function discFitToleratesNoise(tc)
            rng(1); b = discChords(tc.g, [2 -1.5], 35); b = b + 0.15*randn(size(b));
            c = fitDiscFromSinogram(b, tc.g, 35, 100);
            tc.verifyLessThan(norm(c - [2 -1.5]), 0.2);
        end
        function beamHardeningInverts(tc)
            L = linspace(1,70,500)'; p = 0.05*L - 1.5e-4*L.^2;
            co = beamHardening('fit', p, L);
            tc.verifyEqual(beamHardening('apply', p, co), L, 'AbsTol', 0.1);
        end
        function gradientIsRotationInvariant(tc)
            m = discMask(tc.g, [0 0], 25); rng(2); x = rand(nnz(m),1);
            K0 = diffOperator(m, 0, 1, 1); K1 = diffOperator(m, 0.7, 1, 1); n = nnz(m);
            t = @(K) sqrt(sum(reshape(K*x, n, 2).^2, 2));
            tc.verifyEqual(t(K0), t(K1), 'AbsTol', 1e-12);
            tc.verifyEqual(norm(K0*ones(n,1)), 0, 'AbsTol', 1e-12);
        end
        function solverMatchesClosedForm(tc)
            % A = I and K = 0 leaves a projection of b onto [0,1]
            rng(3); n = 50; b = 2*randn(n,1);
            x = solveBinaryTV(speye(n), b, sparse(2*n,n), struct('iters',3000,'tol',0));
            tc.verifyEqual(x, min(1,max(0,b)), 'AbsTol', 1e-4);
        end
        function solverSatisfiesOptimality(tc)
            % one-dimensional TV denoising: compare with quadprog on the dual
            rng(4); n = 40; b = [zeros(20,1); ones(20,1)] + 0.1*randn(n,1); b = 0.2+0.6*b;
            D = spdiags([-ones(n,1) ones(n,1)], [0 1], n, n); D(n,:) = 0; lam = 0.1;
            x = solveBinaryTV(speye(n), b, [lam*D; 0*D], struct('iters',20000,'tol',0));
            H = full(D*D'); H = (H+H')/2;
            o = optimoptions('quadprog','Display','off','OptimalityTolerance',1e-12);
            z = quadprog(H, -D*b, [], [], [], [], -lam*ones(n,1), lam*ones(n,1), [], o);
            tc.verifyEqual(x, min(1,max(0, b - D'*z)), 'AbsTol', 1e-3);
        end
        function concavePenaltyDrivesToBinary(tc)
            b = [0.4; 0.6]; o = struct('gamma', [0 1.5 1.5 1.5], 'iters', 2000, 'tol', 0);
            x = solveBinaryTV(speye(2), b, sparse(4,2), o);
            tc.verifyEqual(x, [0; 1], 'AbsTol', 1e-3);
        end
        function clippedArcIsRejected(tc)
            ct.parameters.angles = 0:0.5:360; ct.sinogram = zeros(4, 721);
            r = limitArc(ct, 300, 60); tc.verifySize(r.sinogram, [4 121]);
            tc.verifyError(@() limitArc(ct, 335, 60), ?MException);
        end
        function mccKnownValues(tc)
            G = [1 1 0 0];
            tc.verifyEqual(mccScore(G, G), 1);
            tc.verifyEqual(mccScore(~G, G), -1);
            tc.verifyEqual(mccScore([1 0 1 0], G), 0);
        end
    end
end
function f = softDisc(g, c, R)
s = ((1:8) - 4.5)/8*g.dx; f = zeros(g.N);
x = ((1:g.N) - (g.N+1)/2)*g.dx; [X, Y] = meshgrid(x, -x);
for a = s, for b = s, f = f + ((X+a-c(1)).^2 + (Y+b-c(2)).^2 <= R^2)/64; end, end
end
