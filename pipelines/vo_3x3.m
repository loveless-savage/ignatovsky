%% compare OAP and Ignatovsky model results in a 3x3 grid with lineouts
oap = deg2rad(60);
oaphi = deg2rad(0);
zoffset = 5*z0;
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);

[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
[Ex,Ey,Ez] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
[Exp,Eyp,Ezp] = OAP(x,y,z,oap,oaphi);
[Exs,Eys,Ezs] = Singh(x,y,z);

FieldCrossRender(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',Exs,Eys,Ezs,'Singh',...
	paramText='$z=%.2f z_0$\\\\$\\theta=%d^\\circ,\\ \\phi=%d^\\circ$',drawLegend=true,figX=0.5,...
	paramVal=[zoffset/z0;rad2deg(oap);rad2deg(oaphi)],...relativePhase=true,...
	figX=0,figY=0);
%	figWidth=14,invisible=true);
%saveas(gcf,"figures/test.tif");
close
