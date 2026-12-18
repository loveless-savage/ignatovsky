%% show difference between Ignatovsky and OAP (sliding off focal plane along z)
global igN;
oap = 0;
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
oaphi = 0;
zrange_pre = (0:0.1:1)*atan(10);
zrange = tan(zrange_pre)*z0;
x = zeros([N N length(zrange)]);
y = x;
z = x;
Ex = x;
Ey = x;
Ez = x;
Exs = x;
Eys = x;
Ezs = x;
for n=1:length(zrange)
	zoffset=zrange(n);
	igN = 47 + ceil(12*zoffset/z0);
	[x(:,:,n),y(:,:,n),z(:,:,n),xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	[Exs(:,:,n),Eys(:,:,n),Ezs(:,:,n)] = Singh(x(:,:,n),y(:,:,n),z(:,:,n));
	n
end
params = {'paramText','$z=%.2f z_0$',...
		  'drawLegend',true,'relativePhase',true,'figWidth',14,'invisible',true};
save('data/sn_tour.mat')
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exs,Eys,Ezs,'Singh',...
	paramVals=zrange/z0, renderParams=params, live=false, movieName="sn_sweep_fine");
