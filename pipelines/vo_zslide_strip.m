%% show difference between Ignatovsky and OAP (sliding off focal plane along z)
oap = deg2rad(90);
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
oaphi = 0;
zrange = (0:0.2:3).^1.5*z0;
%zrange = tan(0:0.1:1.4)*z0;
x = zeros([N N length(zrange)]);
y = x;
z = x;
Ex = x;
Ey = x;
Ez = x;
Exp = x;
Eyp = x;
Ezp = x;
Exs = x;
Eys = x;
Ezs = x;
for n=1:length(zrange)
	zoffset=zrange(n);
	[x(:,:,n),y(:,:,n),z(:,:,n),xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n)] = OAP(x(:,:,n),y(:,:,n),z(:,:,n),oap,oaphi);
	[Exs(:,:,n),Eys(:,:,n),Ezs(:,:,n)] = Singh(x(:,:,n),y(:,:,n),z(:,:,n));
	Ez(:,:,n) = Ez(:,:,n)/max(Ex(:,:,n),[],'all')*max(Exp(:,:,n),[],'all');
	Ey(:,:,n) = Ey(:,:,n)/max(Ex(:,:,n),[],'all')*max(Exp(:,:,n),[],'all');
	Ex(:,:,n) = Ex(:,:,n)/max(Ex(:,:,n),[],'all')*max(Exp(:,:,n),[],'all');
	n
end
params = {'paramText','$z=%.1fz_0$\\\\$\\theta=90^\\circ,\\ \\phi=0^\\circ$',...
		  'drawLegend',true,'relativePhase',true,...
		  'figX',0,'figY',0,'lineangz',0};
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',Exs,Eys,Ezs,'Singh',...
	paramVals=zrange/z0, renderParams=params, live=true, movieName="vo_zslide_strip");
