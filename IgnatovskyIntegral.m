%% circular gaussian pulse, integrating off a full parabolic mirror.
function [Ex,Ey,Ez,Bx,By,Bz]=IgnatovskyIntegral(x,y,z,oap,oaphi)
global k f igN;

%% mirror + beam setup
% set up coordinate grid against mirror surface, as well as laser envelope and integration differential
[xi,yi,Env,dA] = mirror(igN,oap,oaphi);
% normalization constant for mirror-related unit vectors
znorm = 1 + (xi.^2 + yi.^2)/4/f^2;
% propagation direction off of all points on the mirror
kx = -xi/f./znorm;
ky = -yi/f./znorm;
kz = 2./znorm-1;
% E and B field polarizations
[pex,pey,pez,pbx,pby,pbz] = pvec(xi,yi);

%% integrate over all points within the mask
Ex = 0*x;
Ey = Ex;
Ez = Ex;
Bx = Ex;
By = Ex;
Bz = Ex;
% mask matrix to reduce integration steps
mask = (Env>1e-4);
kx(~mask)=0; pex(~mask)=0; pbx(~mask)=0;
ky(~mask)=0; pey(~mask)=0; pby(~mask)=0;
kz(~mask)=0; pez(~mask)=0; pbz(~mask)=0;
Env(~mask)=0;

for m=1:numel(x)
    % E-field scalar portion
    E_intg = Env(mask) ./ znorm(mask) ...
        .* exp(1i*k*(kx(mask).*x(m) ...
                   + ky(mask).*y(m) ...
                   + kz(mask).*z(m))) ...
        .* exp(1i*(k*f))*k/(2*pi*f);
    % vector portions
    Ex(m) = dA*sum(E_intg.*pex(mask),"all");
    Ey(m) = dA*sum(E_intg.*pey(mask),"all");
    Ez(m) = dA*sum(E_intg.*pez(mask),"all");
	if nargout>3
		Bx(m) = dA*sum(E_intg.*pbx(mask),"all");
		By(m) = dA*sum(E_intg.*pby(mask),"all");
		Bz(m) = dA*sum(E_intg.*pbz(mask),"all");
	end
end

