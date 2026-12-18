%% show difference between Ignatovsky and OAP (sliding off focal plane along z)
global igN;
oap = deg2rad(90);
wbeam = f/2/fnum*sec(oap/2)^2; % convert from effective focal length to parent focal length
oaphi = 0;
% zoffset range that grows with tan(t)
zrange_pre = (0:1/150:1)*atan(10);
zrange = tan(zrange_pre)*z0;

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
	igN = 43 + ceil(25*zoffset/z0); % increase Ignatovsky integration resolution as we get farther along z
	[x(:,:,n),y(:,:,n),z(:,:,n),xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n)] = OAP(x(:,:,n),y(:,:,n),z(:,:,n),oap,oaphi);
	[Exs(:,:,n),Eys(:,:,n),Ezs(:,:,n)] = Singh(x(:,:,n),y(:,:,n),z(:,:,n));
	n
end
% render parameters
params = {'paramText','$z=%.2f z_0$\\\\$\\theta=90^\\circ,\\,\\phi=0^\\circ$',...
		  'drawLegend',true,'relativePhase',true,'figWidth',14,'invisible',true};
% save computed data
save('data/oap_zslide.mat')


%% render all frames in sequence
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',Exs,Eys,Ezs,'Singh',...
	paramVals=zrange/z0, renderParams=params, live=false, movieName="fig7_oap_zslide");
% render still frame
%n = 48;
%params{end}=false; % make figure visible
%FieldCrossRender(x(:,:,n),y(:,:,n),...
%	Ex(:,:,n),Ey(:,:,n),Ez(:,:,n),'Ignatovsky',...
%	Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n),'OAP',...
%	Exs,Eys,Ezs,'Singh',...
%	'paramVal',[oaprange(n);oaphirange(n)],'lineangy',linyrange(n),params{:});
