%% show B fields (azimuthal orbit)
oap = deg2rad(90);
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
oaphirange = 0:15:90;
zoffset = 1;
[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
Ex = zeros([size(x) length(oaphirange)]);
Ey = Ex;
Ez = Ex;
Bx = Ex; By = Ex; Bz = Ex;
Exp = Ex; Eyp = Ex; Ezp = Ex;
Bxp = Ex; Byp = Ex; Bzp = Ex;
for n=1:length(oaphirange)
	oaphi=deg2rad(oaphirange(n));
	[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot,Bxrot,Byrot,Bzrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	[Bx(:,:,n),By(:,:,n),Bz(:,:,n)] = rot(Bxrot,Byrot,Bzrot,oap,oaphi);
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n),Bxp(:,:,n),Byp(:,:,n),Bzp(:,:,n)] = OAP(x,y,z,oap,oaphi);
	%[Exs(:,:,n),Eys(:,:,n),Ezs(:,:,n)] = Singh(x(:,:,n),y(:,:,n),z(:,:,n));

	Ez(:,:,n) = Ez(:,:,n)/max(Ex(:,:,n),[],'all')*max(abs(Exp(:,:,n)),[],'all');
	Ey(:,:,n) = Ey(:,:,n)/max(Ex(:,:,n),[],'all')*max(abs(Exp(:,:,n)),[],'all');
	Ex(:,:,n) = Ex(:,:,n)/max(Ex(:,:,n),[],'all')*max(abs(Exp(:,:,n)),[],'all');
	Bz(:,:,n) = Bz(:,:,n)/max(By(:,:,n),[],'all')*max(abs(Byp(:,:,n)),[],'all');
	Bx(:,:,n) = Bx(:,:,n)/max(By(:,:,n),[],'all')*max(abs(Byp(:,:,n)),[],'all');
	By(:,:,n) = By(:,:,n)/max(By(:,:,n),[],'all')*max(abs(Byp(:,:,n)),[],'all');
	fprintf("render n=%d\n",n);
end
params = {'paramText','$\\theta=90^\\circ,\\ \\phi=%d^\\circ$',...
		  'drawLegend',true,'drawLineout',true,'relativePhase',true,'isB',true,...
		  'figX',0,'figY',0,'lineangx',-pi/4,'lineangy',0,'lineangz',pi/2};
FieldCrossMovie(x,y,Bx,By,Bz,'Ignatovsky',Bxp,Byp,Bzp,'OAP',...
	paramVals=oaphirange, renderParams=params, live=true, movieName="bo_orbit90_strip");
