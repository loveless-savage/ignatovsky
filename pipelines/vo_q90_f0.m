%% compare OAP and Ignatovsky model results, accommodating for focal width scaling
oap = deg2rad(30);
oaphi = deg2rad(0);
zoffset = 10;
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);

[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
[Ex,Ey,Ez] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
[Exp,Eyp,Ezp] = OAP(x,y,z,oap,oaphi);

FieldCrossRender(x,y,Exp,Eyp,Ezp,altE={Ex,Ey,Ez},...
	paramText='OAP ($\\theta=30^\\circ,\\ z=10\\lambda$)',...
	drawLegend=true,figWidth=15.625);
