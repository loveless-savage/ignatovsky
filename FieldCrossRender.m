%% this script takes a cross section of the beam & renders several models on top of one another with lineouts
classdef FieldCrossRender
properties
	fig % figure itself
	drawLineout = true; % whether to include 2D lower row
	drawAll = true; % if false, only draw the first phase-plot row
	isB = false; % change label formatting when rendering E and B
	drawMirror = false; % are we adding mirror decorations to the top plot?
	drawHeader = true; % phase color bar
	drawLegend = true; % lineout legend in upper right
	relativePhase = false; % whether to compensate for rapid phase changes in x (always use when zoffset != 0)
	lineangx = 0; % angles of lineout cross sections
	lineangy = pi/4;
	lineangz = 0;
end
properties (SetAccess = private)
	ax = {} % plots
	ay = {}
	az = {}
	figWidth = 10
	% components of figHeight are:
	% 1. total figure height in Inches
	% 2. normalized vertical alignment of first (top) image row
	% 3. normalized vertical alignment of second image row
	% 4. normalized vertical alignment of third image row (or lineout plots)
	% 5. normalized image height
	% 6. normalized vertical alignment of header colorbar
	% 7. normalized colorbar height
	figHeight = [7.2 0.49 0.09 0.09 0.33 0.89 0.05];
	sf = 1 % scaling factor, comparing to width 10"
	paramText = "$z = %3.2f \\lambda$"; % left corner text
	paramVal = 0; % value to substitute into paramText
	tickScale = 2/3;
	mirrorRimfscale = 1.35; % how far outside theta=90 are we showing on a mirror surface?
end

methods
function F = FieldCrossRender(x, y, Ex, Ey, Ez, rowLabel, options)
	arguments
		x double % observation coordinates (grids)
		y double
	end
	arguments (Repeating)
		Ex double % field components
		Ey double
		Ez double
		rowLabel string % name of field
	end
	arguments
		% name-value arguments
		options.figX double = 6.9 %0.0,6.9,13.8
		options.figY double = 4.0
		options.figWidth double = 10
		options.paramText string = ''
		options.paramVal double
		options.drawLineout logical = true
		options.lineangx double
		options.lineangy double
		options.lineangz double
		options.drawAll logical = true
		options.isB logical = false
		options.mirrorRimfscale double
		options.drawHeader logical = true
		options.drawLegend logical = false
		options.relativePhase logical = false
		options.invisible logical = false
	end

	if isfield(options,'figWidth')
		F.figWidth = options.figWidth;
		F.sf = F.figWidth/10;
	end
	if isfield(options,'paramText')
		F.paramText = options.paramText;
	end
	if isfield(options,'paramVal')
		F.paramVal = options.paramVal;
	end
	if isfield(options,'drawLineout')
		F.drawLineout = options.drawLineout;
	end
	if isfield(options,'lineangx')
		F.lineangx = options.lineangx;
	end
	if isfield(options,'lineangy')
		F.lineangy = options.lineangy;
	end
	if isfield(options,'lineangz')
		F.lineangz = options.lineangz;
	end
	if isfield(options,'drawAll')
		F.drawAll = options.drawAll;
	end
	if isfield(options,'isB')
		F.isB = options.isB;
	end
	if isfield(options,'mirrorRimfscale')
		F.drawMirror = true;
		F.mirrorRimfscale = options.mirrorRimfscale;
	end
	if isfield(options,'drawHeader')
		F.drawHeader = options.drawHeader;
	end
	if F.drawLineout==1 && F.drawHeader==1 && isfield(options,'drawLegend')
		F.drawLegend = options.drawLegend;
	end
	if isfield(options,'relativePhase')
		F.relativePhase = options.relativePhase;
	end

	numRows = max(length(Ex)*F.drawAll,1);
	switch (numRows+F.drawLineout)
		% figure heights for 1 plot row
		case 1
			if F.drawHeader==0 % no header
				F.figHeight(1:5) = [3.2*F.sf 0.1   0.1   0.1   0.74];
			else % header
				F.figHeight(1:7) = [4.0*F.sf 0.078 0.078 0.078 0.6  0.8   0.09];
			end
		% figure heights for 2 plot rows
		case 2
			if options.drawHeader==0
				F.figHeight(1:5) = [6.4*F.sf 0.55  0.1   0.1   0.37];
			else % header
				F.figHeight(1:7) = [7.2*F.sf 0.49  0.09  0.09  0.33 0.89  0.05];
			end
		% figure heights for 3 plot rows
		otherwise
			if F.drawHeader==0 % no header
				F.figHeight(1:5) = [9.6*F.sf 0.7   0.4   0.1   0.247];
			else % header
				F.figHeight(1:7) = [10.4*F.sf 0.64 0.36  0.08  0.23  0.92 0.034];
			end
	end

	params = {'Units','Inches','Position', ...
		[options.figX options.figY options.figWidth F.figHeight(1)],...
		'InvertHardcopy','off','Color','white'};
	if options.invisible==1
		params = {params{:},'Visible','off'};
	end
	F.fig = figure(params{:});

	F = F.Render(x, y, Ex, Ey, Ez, rowLabel, F.paramVal);
end

function F = Render(F, x, y, Ex, Ey, Ez, rowLabel, paramVal)
	if nargin>7
		F.paramVal = paramVal;
	end
	clf(F.fig);
	set(0,'DefaultAxesFontSize',18);

	if ~iscell(Ex)
		Ex = {Ex};
		Ey = {Ey};
		Ez = {Ez};
		rowLabel = {rowLabel};
	end
	% normalize each field
	for k=1:length(Ex)
		% if plotting the B field, we want to normalize relative to B_y
		if F.isB %&& k==2
			Eref = Ey{k};
		else
			Eref = Ex{k};
		end
		E0 = max(abs(Eref),[],"all");
		Ex{k} = Ex{k}/E0;
		Ey{k} = Ey{k}/E0;
		Ez{k} = Ez{k}/E0;
	end

	% how many phase plots should we draw?
	if F.drawAll==1
		% draw as many as 3 rows -- or 2, if also drawing a lineout
		rowRange = 1:min(length(Ex),3-F.drawLineout);
	else
		% if !F.drawAll, just draw 1 row
		rowRange = 1;
	end
	% draw phase plots
	for k=rowRange
		F = F.drawRow(k,x,y,Ex{k},Ey{k},Ez{k},rowLabel{k});
	end
	% draw lineout if requested
	if F.drawLineout==1 % draw lineout row on bottom
		F = F.lineout(x,y,Ex,Ey,Ez,rowLabel);
	end

	% header
	if F.drawHeader==1
		headStr = sprintf(F.paramText,F.paramVal);
		headStr = split(headStr,"\\");
		annotation('textbox',[.05 F.figHeight(6) .25 F.figHeight(7)],...
			'String',headStr,'Interpreter','latex','FontSize',20,...
			'VerticalAlignment','bottom','EdgeColor','none');
		F = F.colorbar();
	end
	% scale label text with figure size
	fontsize(F.fig,scale=F.sf);
end

function F = drawRow(F, rowNum, x, y, Ex, Ey, Ez, label)
	rowHeight = F.figHeight(rowNum+1);

	% value ranges
	xrange = x(1,:);
	yrange = y(:,1)';
	% min/max values
	if F.drawMirror==1 && rowNum==1 % zoom out if drawing full mirror surface (top row only)
		xmax = 2*F.mirrorRimfscale;
		xmin = -xmax; ymin = xmin; ymax = xmax;
		if length(F.paramVal)<2
			oap = F.paramVal;
			oaphi = 0;
		else
			oap = F.paramVal(1);
			oaphi = F.paramVal(2);
		end
	else % normal FOV boundary
		xmax = (max(xrange)-min(xrange))/2; xmin = -xmax;
		ymax = (max(yrange)-min(yrange))/2; ymin = -ymax;
		if F.drawMirror==1 % rescale secondary rows in terms of f
			global f;
			xmin = xmin/f; xmax = xmax/f;
			ymin = ymin/f; ymax = ymax/f;
		end
	end

	% if plotting the B field, we want to normalize relative to B_y
	if F.isB %&& rowNum==2
		Eref = Ey;
	else
		Eref = Ex;
	end
	% global or local phase correction?
	if F.relativePhase==0
		Eref = max(Eref,[],"all");
	end
	E0phase = abs(Eref)./Eref;

	Ex0 = max(abs(Ex),[],"all");
	Ey0 = max(abs(Ey),[],"all");
	Ez0 = max(abs(Ez),[],"all");
	xdigits = ceil(-log10(Ex0));
	ydigits = ceil(-log10(Ey0));
	zdigits = ceil(-log10(Ez0));

	% left axes: x-cross section
	F.ax{rowNum}=axes('position',[.08 rowHeight .25 F.figHeight(5)]);
	% render complex phase
	image([xmin xmax],[ymin ymax],PhaseColor(Ex/Ex0.*E0phase,5));
	set(F.ax{rowNum},'YDir','normal'); % image() reverses y-axis coordinates
	axis square;
	axis off;
	hold on
	% if drawing mirror surface (top row only)
	if F.drawMirror==1 && rowNum==1
		mirrorDecorations(oap,oaphi);
	end
	% formatted title
	titleStr = '';
	if F.drawMirror==1
		titleStr = "$\mathbf{\hat{p}}^{(E)}_x";
		if rowNum>1
			titleStr = join([titleStr "\,E_{env}"]);
		end
		titleStr = join([titleStr "(x',\,y')$"]);
	elseif F.isB %&& rowNum==2
		if F.relativePhase==1
			titleStr = sprintf("$c B_x / ( %.3f |E_A| e^{i\\delta} )$", Ex0);
		else
			titleStr = sprintf("$c B_x / ( %.3f |E_A| )$", Ex0);
		end
	elseif F.relativePhase==1
		titleStr = '$E_x / (|E_A| e^{i\delta})$';
	else
		titleStr = "$E_x / |E_A|$";
	end
	title(titleStr,'Interpreter','latex')
	% lineout section line
	if F.drawLineout==1
		plot3(cos(F.lineangx)*[xmin,xmax],sin(F.lineangx)*[ymin,ymax],[2,2],...
			'w--','LineWidth',2*F.sf);
	end
	hold off

	% middle axes: y-cross section
	F.ay{rowNum}=axes('position',[.38 rowHeight .25 F.figHeight(5)]);
	% render complex phase
	image([xmin xmax],[ymin ymax],PhaseColor(Ey/Ey0.*E0phase,5));
	set(F.ay{rowNum},'YDir','normal');
	axis square;
	axis off;
	hold on
	% if drawing mirror surface (top row only)
	if F.drawMirror==1 && rowNum==1
		mirrorDecorations(oap,oaphi);
	end
	% formatted title
	titleStr = '';
	if F.drawMirror==1
		titleStr = "$\mathbf{\hat{p}}^{(E)}_y";
		if rowNum>1
			titleStr = join([titleStr "\,E_{env}"]);
		end
		titleStr = join([titleStr "(x',\,y')$"]);
	elseif F.isB %&& rowNum==2
		if F.relativePhase==1
			titleStr = "$c B_y / (|E_A| e^{i\delta})$";
		else
			titleStr = "$c B_y / |E_A|$";
		end
	elseif F.relativePhase==1
		titleStr = sprintf("$E_y / ( %.3f |E_A| e^{i\\delta})$",Ey0);
	else
		titleStr = sprintf("$E_y / ( %.3f |E_A| )$", Ey0);
	end
	title(titleStr,'Interpreter','latex')
	% cross-section line (diagonal on this one)
	if F.drawLineout==1
		plot3(cos(F.lineangy)*[xmin,xmax],sin(F.lineangy)*[ymin,ymax],[2,2], ...
			'w--','LineWidth',2*F.sf);
	end
	hold off

	% right axes: z-cross section
	F.az{rowNum}=axes('position',[.68 rowHeight .25 F.figHeight(5)]);
	% render complex phase
	image([xmin xmax],[ymin ymax],PhaseColor(Ez/Ez0.*E0phase,5));
	set(F.az{rowNum},'YDir','normal');
	axis square;
	%axis off;
	hold on
	% if drawing mirror surface (top row only)
	if F.drawMirror==1 && rowNum==1
		mirrorDecorations(oap,oaphi);
	end
	% formatted title
	titleStr = '';
	if F.relativePhase==1
		titleStr = 'e^{i\psi_x}';
	end
	if F.drawMirror==1
		titleStr = "$\mathbf{\hat{p}}^{(E)}_z";
		if rowNum>1
			titleStr = join([titleStr "\,E_{env}"]);
		end
		titleStr = join([titleStr "(x',\,y')$"]);
	elseif F.isB %&& rowNum==2
		if F.relativePhase==1
			titleStr = sprintf("$c B_z / ( %.3f |E_A| e^{i\\delta})$", Ez0);
		else
			titleStr = sprintf("$c B_z / ( %.3f |E_A| )$", Ez0);
		end
	elseif F.relativePhase==1
		titleStr = sprintf("$E_z / ( %.3f |E_A| e^{i\\delta})$", Ez0);
	else
		titleStr = sprintf("$E_z / ( %.3f |E_A| )$", Ez0);
	end
	title(titleStr,'Interpreter','latex')
	% cross-section line
	if F.drawLineout==1
		plot3(cos(F.lineangz)*[xmin,xmax],sin(F.lineangz)*[ymin,ymax],[2,2],...
			'w--','LineWidth',2*F.sf);
	end
	% label axes
	%ylabel('$r / \lambda$','Interpreter','latex');
	set(F.az{rowNum},'YAxisLocation','right','TickLabelInterpreter','latex');
	F.az{rowNum}.XTick = [];
	F.az{rowNum}.YTick = [ymin 0 ymax] * F.tickScale;
	sideLabelText = '$\ \rho / \lambda$';
	if F.drawMirror==1
		sideLabelText = '$\ r / f$';
	end
	F.az{rowNum}.YTickLabel = ...
		{sprintf('%3.1f',ymin*F.tickScale) sideLabelText sprintf('%3.1f',ymax*F.tickScale)};
	hold off

	% side label
	annotation('textbox',[.08 rowHeight F.figHeight(5) 0.06],...
		'String',label,'Interpreter','latex','FontSize',24,...
		'EdgeColor','none','FitBoxToText',false,'Rotation',90,...
		'HorizontalAlignment','center','VerticalAlignment','middle');
end

function F = lineout(F,x,y,Ex,Ey,Ez,label)
	xrange = x(1,:);
	yrange = y(:,1)';
	% interpolate string of points from each matrix to get cross sections
	xmin = min(xrange); xmax = max(xrange);
	for k=1:min(length(Ex),3)
		Exf{k} = interp2(x,y,abs(Ex{k}),...
			cos(F.lineangx)*xrange,sin(F.lineangx)*yrange);
		Eyf{k} = interp2(x,y,abs(Ey{k}),...
			cos(F.lineangy)*xrange,sin(F.lineangy)*yrange);
		Ezf{k} = interp2(x,y,abs(Ez{k}),...
			cos(F.lineangz)*xrange,sin(F.lineangz)*yrange);
	end
	% colors + styles
	clrs = {[200,0,0]/255,[49,54,143]/255,[49,54,143]/255};
	stls = {'-','-','--'};

	% left axes: x-cross section
	F.ax{end+1}=axes('position',[.08 F.figHeight(4) .25 F.figHeight(5)]);
	hold on
	for k=1:min(length(Ex),3)
		plot(xrange,Exf{k},stls{k},'Color',clrs{k},'LineWidth',1.5,'DisplayName',label{k});
	end
	hold off
	set(F.ax{end},'YDir','normal','TickLabelInterpreter','latex');
	% label axes
	xlabel('$\rho / \lambda$','Interpreter','latex');
	xlim([xmin xmax]);
	ylim(1.05*ylim);
	F.ax{end}.XTick = [xmin 0 xmax] * F.tickScale;
	F.ax{end}.XTickLabel = {sprintf('%3.1f',xmin*F.tickScale) '0' sprintf('%3.1f',xmax*F.tickScale)};
	F.ax{end}.YTick = [0 1];
	F.ax{end}.TickLength = [0.03 0.025];
	axis square;
	% formatted title
	title('$\left| E_x \right| / |E_A|$', 'Interpreter','latex'); % tilde
	% include a legend box in the upper-right corner of the figure
	if F.drawLegend==1
		la=legend('Position',[0.75 F.figHeight(6) .11 .05],...
			'Interpreter','latex','FontSize',14);
		set(la,'Position',get(la,'Position') + [0 .01 0 0]);
	end

	% middle axes: y-cross section
	F.ay{end+1}=axes('position',[.38 F.figHeight(4) .25 F.figHeight(5)]);
	hold on
	ymaxval = 0.01;
	for k=1:min(length(Ex),3)
		plot(xrange,Eyf{k},stls{k},'Color',clrs{k},'LineWidth',1.5);
		ymaxval = max([ymaxval Eyf{k}]);
	end
	hold off
	set(F.ay{end},'YDir','normal','TickLabelInterpreter','latex');
	% label axes
	xlabel('$\rho / \lambda$','Interpreter','latex');
	xlim([xmin xmax]);
	ylim([0 1.05*ymaxval]);
	F.ay{end}.XTick = [xmin 0 xmax] * F.tickScale;
	F.ay{end}.XTickLabel = {sprintf('%3.1f',xmin*F.tickScale) '0' sprintf('%3.1f',xmax*F.tickScale)};
	F.ay{end}.YTick = [0 0.01 0.1];
	F.ay{end}.TickLength = [0.03 0.025];
	axis square;
	% formatted title
	title(['$\left| E_y \right| / |E_A|$'], 'Interpreter','latex')

	% right axes: z-cross section
	F.az{end+1}=axes('position',[.68 F.figHeight(4) .25 F.figHeight(5)]);
	hold on
	zmaxval = 0.1;
	for k=1:min(length(Ex),3)
		plot(xrange,Ezf{k},stls{k},'Color',clrs{k},'LineWidth',1.5);
		zmaxval = max([zmaxval Ezf{k}]);
	end
	hold off
	set(F.az{end},'YDir','normal','TickLabelInterpreter','latex');
	% label axes
	xlabel('$\rho / \lambda$','Interpreter','latex');
	xlim([xmin xmax]);
	ylim([0 1.05*zmaxval]);
	F.az{end}.XTick = [xmin 0 xmax] * F.tickScale;
	F.az{end}.XTickLabel = {sprintf('%3.1f',xmin*F.tickScale) '0' sprintf('%3.1f',xmax*F.tickScale)}; % TODO: nice?
	F.az{end}.YTick = [0 0.01 0.1];
	F.az{end}.TickLength = [0.03 0.025];
	axis square;
	% formatted title
	title(['$\left| E_z \right| / |E_A|$'], 'Interpreter','latex')
end

function F = colorbar(F)
	acb=axes('position',[.38 F.figHeight(6) .25 F.figHeight(7)],...
		'DefaultAxesFontSize',16);
	% render spectrum of phase colors
	phase = 0:pi/50:2*pi;
	amplitude = 0:0.02:1;
	[P,A] = meshgrid(phase,amplitude);
	image([0 2*pi],[0 1],PhaseColor(A.*exp(1i*P),5));
	set(acb,'YDir','normal','XAxisLocation','top','TickLabelInterpreter','latex');
	% label axes
	xlabel('phase','Interpreter','latex');
	ylabel('amp.','Interpreter','latex');
	% add range labels to axes
	acb.XTick = [0 pi 2*pi];
	acb.XTickLabel = {'0','$\pi$','$2\pi$'};
	acb.YTick = [-1 0 1];
	% reposition x-axis label
	xlabh = get(acb,'XLabel');
	set(xlabh,'Position',get(xlabh,'Position') - [0 .04 0]);
end

end % methods
end % classdef

function mirrorDecorations(oap,oaphi)
	global f fnum;
	circleq = 0:0.01:6.3;
	% draw traces on mirror surface
	wtrace=2*tan([pi/8,pi/4]);
	tracex=cos(circleq')*wtrace;
	tracey=sin(circleq')*wtrace;
	rtrace=2*[-1;1];
	rtracex=rtrace*cos((0:3)*pi/4);
	rtracey=rtrace*sin((0:3)*pi/4);
	hold on
	plot(tracex,tracey,rtracex,rtracey,'Color',[0.1 0.2 0.9],'LineWidth',2)

	% trace beam envelope incident on mirror
	wbeam = 0.5/fnum*secd(oap/2)^2;
	x0 = 2*tand(oap/2)*cosd(oaphi);
	y0 = 2*tand(oap/2)*sind(oaphi);
	circlex = wbeam*cos(circleq) + x0;
	circley = wbeam*sin(circleq) + y0;
	plot(circlex,circley,'cyan','LineWidth',3);
end
