%% modified Singh model for an Off-Axis Parabola (OAP)
function [Ex,Ey,Ez,Bx,By,Bz]=OAP(x,y,z,oap,oaphi)
global k z0 w0;

% intermediate values
Z=z0+i*z; % coherence length w/ z phase
psi=exp(-k/2*(x.^2+y.^2)./Z); % cross-sectional gaussian envelope
scale=psi.*(sqrt(8)*z0./Z); % scalar field amplitude

% vector elements
Ex=scale;
Ey=scale.*(x.*y/2./Z.^2 + i*tan(oap/2).*(cos(oaphi).*y-sin(oaphi).*x)./Z);
Ez=scale.*(-i*x./Z + tan(oap/2)*cos(oaphi)*(...
	-w0^2./Z.^2+y.^2./Z.^2.*(1+z0/2./abs(Z))+x.^2./Z.^2.*(2*z0./Z)));
if nargout>3
	Bx=scale.*(x.*y/2./Z.^2 + i*tan(oap/2).*(sin(oaphi).*x-cos(oaphi).*y)./Z);
	By=scale;
	Bz=scale.*(-i*y./Z + tan(oap/2)*sin(oaphi)*(...
		-w0^2./Z.^2+x.^2./Z.^2.*(1+z0/2./abs(Z))+y.^2./Z.^2.*(2*z0./Z)));
end
