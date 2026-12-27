%% show difference between Ignatovsky and OAP (off-axis sweep)
%oaprange   = cat(2,     0:90,   repelem(90,1,91), 90:-1:11,   repelem(10,1,90)); % OAP angles
%oaphirange = cat(2,  zeros(1,91),     0:90,   repelem(90,1,80),   90:-1:1); % azimuthal angles
%linyrange  = cat(2,repelem(45,1,91), -90:0,   repelem(45,1,170))*pi/180; % y-component lineout slice angle
oaprange = [0 30 60 90 90 90 90 50 10 10 10];
oaphirange = [0 0 0 0 30 60 90 90 90 60 30];
linyrange = repelem(pi/4,1,11);%[pi/4 pi/4 pi/4 -pi/4];
zoffset = 0;

% Ignatovsky grids
Ex = zeros([size(x) length(oaprange)]);
Ey = Ex;
Ez = Ex;
% OAP grids
Exp = Ex;
Eyp = Ex;
Ezp = Ex;
for n=1:length(oaprange)
	oap=deg2rad(oaprange(n));
	%wbeam = f/2/fnum*sec(oap/2)^2; % adjust beam width to keep effective fnum constant
	oaphi=deg2rad(oaphirange(n));
	% compute Ignatovsky in rotated coordinates
	[x,y,z,xrot,yrot,zrot] = camera(N,zoffset,-oap,oaphi);
	[Exrot,Eyrot,Ezrot] = IgnatovskyIntegral(xrot,yrot,zrot,oap,oaphi);
	[Ex(:,:,n),Ey(:,:,n),Ez(:,:,n)] = rot(Exrot,Eyrot,Ezrot,oap,oaphi);
	% compute OAP in beam coordinates
	[Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n)] = OAP(x,y,z,oap,oaphi);
	fprintf("compute n=%d\n",n)
end
% we only need a single frame of Singh since it's constant
[Exs,Eys,Ezs] = Singh(x,y,z);
% render parameters
params = {'paramText','$\\theta=%d^\\circ,\\,\\phi=%d^\\circ$',...
		  'drawLegend',true,'figWidth',14,'invisible',true};
% save computed data
%save('data/oap_tour.mat');


%% render all frames in sequence
FieldCrossMovie(x,y,Ex,Ey,Ez,'Ignatovsky',Exp,Eyp,Ezp,'OAP',Exs,Eys,Ezs,'Singh',...
	paramVals=[oaprange;oaphirange],lineangy=linyrange,...
	renderParams=params, live=false, movieName="fnum1h3_tour");
% render still frame
%n = 31;
%params{end}=false; % make figure visible
%FieldCrossRender(x,y,Ex(:,:,n),Ey(:,:,n),Ez(:,:,n),'Ignatovsky',...
%	Exp(:,:,n),Eyp(:,:,n),Ezp(:,:,n),'OAP',...
%	Exs,Eys,Ezs,'Singh',...
%	'paramVal',[oaprange(n);oaphirange(n)],'lineangy',linyrange(n),params{:});

