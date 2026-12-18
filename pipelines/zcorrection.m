%wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
%zrange = 0:5;
%zvals = zrange;

for n=1:length(zrange)
	%zoffset=deg2rad(zrange(n));
	%[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	%[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	%[Ex,Ey,Ez] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	zvals(n) = Ez(33,41,n)*max(Ex(:,:,1),[],"all")/max(abs(Ex(:,:,n)),[],'all');
	[~,~,Ezp(:,:,n)]=OAP(x(:,:,n),y(:,:,n),z(:,:,n),oap,oaphi);
	zvalsp(n)= Ezp(33,41,n)*max(Exp(:,:,1),[],"all")/max(abs(Exp(:,:,n)),[],'all');
	n
end
plot(zrange/z0,abs(zvals));
hold on;
plot(zrange/z0,abs(zvalsp));
