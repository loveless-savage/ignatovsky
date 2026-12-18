%% show difference between Ignatovsky and OAP (off-axis sweep)
oaprange = [0 10 30 90];
oaphi = deg2rad(0);
Ex = zeros([size(x) length(oaprange)]);
Ey = Ex;
Ez = Ex;
Exp = Ex;
Eyp = Ex;
Ezp = Ex;
for n=1:length(oaprange)
	oap=deg2rad(oaprange(n));
	wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
	[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n)] = OAP(x,y,z,oap,oaphi);
	n
end
[Exs,Eys,Ezs] = Singh(x,y,z);
params = {'paramText','OAP ($\\theta=%d^\\circ$)',...
		  'drawHeader',true,'drawLineout',true,'drawLegend',true,'figX',0.5};
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',Exs,Eys,Ezs,'Singh',...
	paramVals=oaprange, renderParams=params, live=true, movieName="vo_sweep_strip");
