%% watch Ez scale
oaprange = [0 1 2 3 4 5 6 7 8 10 12 14 16 18 20 22 24 27 30 33 36 39 42 45 50 55 60 65 70 75 80 85 90];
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
	Ez(:,:,n)=Ez(:,:,n)/max(Ex(:,:,n),[],"all");
	Ey(:,:,n)=Ey(:,:,n)/max(Ex(:,:,n),[],"all");
	Ex(:,:,n)=Ex(:,:,n)/max(Ex(:,:,n),[],"all");
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n)] = OAP(x,y,z,oap,oaphi);
	Ezp(:,:,n)=Ezp(:,:,n)/max(Exp(:,:,n),[],"all");
	Eyp(:,:,n)=Eyp(:,:,n)/max(Exp(:,:,n),[],"all");
	Exp(:,:,n)=Exp(:,:,n)/max(Exp(:,:,n),[],"all");
	n
end

eymag=reshape(abs(Ey(28,33,:)),length(oaprange),1)./reshape(abs(Ex(33,33,:)),length(oaprange),1);
plot(oaprange,eymag);
title("Ey/Ex (peak values)");
grid on;
xlabel("$\theta$ (degrees)",Interpreter="latex");
hold on;
plot(oaprange,sin(oaprange*pi/180)*eymag(end));
legend("Ey/Ex","$\\cos^2(\\theta/2)$",Interpreter="latex");
ezmag=reshape(abs(Ez(33,28,:)),length(oaprange),1)./reshape(abs(Ex(33,33,:)),length(oaprange),1);
figure;
plot(oaprange,ezmag);
title("Ez/Ex (peak values)");
grid on;
xlabel("$\theta$ (degrees)",Interpreter="latex");
hold on;
plot(oaprange,cos(oaprange*pi/360).^2*ezmag(1));
legend("Ez/Ex","$\\cos^2(\\theta/2)$",Interpreter="latex");

