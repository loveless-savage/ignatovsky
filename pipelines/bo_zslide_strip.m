%% show B fields (sliding off focal plane along z)
oap = deg2rad(0);
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
oaphi = deg2rad(90);
zrange = (-0.4:0.2:0.4)*z0;
%zrange = tan(0:0.1:1.4)*z0;
x = zeros([N N length(zrange)]);
y = x;
z = x;
Ex = x; Ey = x; Ez = x;
Bx = x; By = x; Bz = x;
Exp = x; Eyp = x; Ezp = x;
Bxp = x; Byp = x; Bzp = x;
for n=1:length(zrange)
	zoffset=zrange(n);
	[x(:,:,n),y(:,:,n),z(:,:,n),xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot,Bxrot,Byrot,Bzrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	[Bx(:,:,n),By(:,:,n),Bz(:,:,n)] = rot(Bxrot,Byrot,Bzrot,oap,oaphi);
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n),Bxp(:,:,n),Byp(:,:,n),Bzp(:,:,n)] = ...
		OAP(x(:,:,n),y(:,:,n),z(:,:,n),oap,oaphi);
	%[Exs(:,:,n),Eys(:,:,n),Ezs(:,:,n)] = Singh(x(:,:,n),y(:,:,n),z(:,:,n));

	Ez(:,:,n) = Ez(:,:,n)/max(Ex(:,:,n),[],'all')*max(abs(Exp(:,:,n)),[],'all');
	Ey(:,:,n) = Ey(:,:,n)/max(Ex(:,:,n),[],'all')*max(abs(Exp(:,:,n)),[],'all');
	Ex(:,:,n) = Ex(:,:,n)/max(Ex(:,:,n),[],'all')*max(abs(Exp(:,:,n)),[],'all');
	Bz(:,:,n) = Bz(:,:,n)/max(By(:,:,n),[],'all')*max(abs(Byp(:,:,n)),[],'all');
	Bx(:,:,n) = Bx(:,:,n)/max(By(:,:,n),[],'all')*max(abs(Byp(:,:,n)),[],'all');
	By(:,:,n) = By(:,:,n)/max(By(:,:,n),[],'all')*max(abs(Byp(:,:,n)),[],'all');
	fprintf("render n=%d\n",n);
end
params = {'paramText','$z=%.1fz_0$\\\\$\\theta=0^\\circ,\\ \\phi=0^\\circ$',...
		  'drawLegend',true,'drawLineout',false,'relativePhase',true,'isB',false,...
		  'figX',0,'figY',0,'lineangz',0};
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',...
	paramVals=zrange/z0, renderParams=params, live=true, movieName="bo_zslide_strip");
