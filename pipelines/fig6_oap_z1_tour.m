%% show difference between Ignatovsky and OAP (sliding off focal plane along z)
oaprange   = cat(2,     0:90,   repelem(90,1,91), 90:-1:11,   repelem(10,1,90)); % OAP angles
oaphirange = cat(2,  zeros(1,91),     0:90,   repelem(90,1,80),   90:-1:1); % azimuthal angles
linyrange  = cat(2,repelem(45,1,91), -90:0,   repelem(45,1,170))*pi/180; % y-component lineout slice angle
%oaprange =   [0 10 30 60 90 90 90 90 90 90 90 60 30 10 10 10 10 10 10];
%oaphirange = [0  0  0  0  0 15 30 45 60 75 90 90 90 90 75 60 45 30 15];
%linyrange=pi/12*[3 3 3 3  6 -5 -4 -3 -2 -1  0  3  3  3  3  3  3  3  3];
zoffset = 1*z0;

% each frame has its own cross-section grid
x = zeros([N N length(oaprange)]);
y = x;
z = x;
% Ignatovsky grids
Ex = x;
Ey = x;
Ez = x;
% OAP grids
Exp = x;
Eyp = x;
Ezp = x;
for n=1:length(oaprange)
	oap=deg2rad(oaprange(n));
	wbeam = f/2/fnum*sec(oap/2)^2; % adjust beam width to keep effective fnum constant
	oaphi=deg2rad(oaphirange(n));
	% compute Ignatovsky in rotated coordinates
	[x(:,:,n),y(:,:,n),z(:,:,n),xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	% compute OAP in beam coordinates
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n)] = OAP(x(:,:,n),y(:,:,n),z(:,:,n),oap,oaphi);
	fprintf("compute n=%d\n",n)
end
[Exs,Eys,Ezs] = Singh(x(:,:,1),y(:,:,1),z(:,:,1));
% render parameters
params = {'paramText','$z=%.2fz_0$\\\\$\\theta=%d^\\circ,\\ \\phi=%d^\\circ$',...
		  'drawLegend',true,'relativePhase',true,'figWidth',14,'invisible',true};
% save computed data
save('data/oap_z1_tour.mat');


%% render all frames in sequence
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',Exs,Eys,Ezs,'Singh',...
	paramVals=[(0*oaprange+zoffset/z0);oaprange;oaphirange],lineangy=linyrange,...
	renderParams=params, live=false, movieName="fig6_oap_z1_tour");
% render still frame
%n = 31;
%params{end}=false; % make figure visible
%FieldCrossRender(x,y,Ex(:,:,n),Ey(:,:,n),Ez(:,:,n),'Ignatovsky',...
%	Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n),'OAP',...
%	Exs,Eys,Ezs,'Singh',...
%	'paramVal',[oaprange(n);oaphirange(n)],'lineangy',linyrange(n),params{:});
