%% show result w/ diagnostic plots
function F = FieldCrossMovie(x, y, Exr, Eyr, Ezr, rowLabel, options)
arguments
	x double % observation coordinates (grids)
	y double
end
arguments (Repeating)
	Exr double % field components
	Eyr double
	Ezr double
	rowLabel string % name of field
end
	arguments
	% name-value arguments
	options.paramVals double % independent variable varying between frames
	options.lineangx double % angle of lineout cross-sections
	options.lineangy double
	options.lineangz double
	options.renderParams cell = {'drawLegend',false };
	options.live logical = false % use arrow keys to interact?
	options.windowName string
	options.movieName string
	options.n double % where to start partway through
end

% extract one layer from a 3D array
function eout = varlengthslice(e,n)
	if isnumeric(e) && size(e,3)>1
		eout = e(:,:,n);
	else
		eout = e;
	end
end
% extract one layer from each 3D array in a repeating-argument list
Eslice = @(E,n) cellfun(@(e) varlengthslice(e,n), E,'UniformOutput',false);
% extract one layer from a list of repeating-argument lists
Elistslice = @(E,n) cellfun(@(e) Eslice(e,n), E,'UniformOutput',false);

% start partway through the frames
nstart = 1;
if isfield(options,'n')
	nstart = options.n;
end


if isfield(options,'paramVals')
	paramVals = options.paramVals;
else
	paramVals = zeros(1,size(Exr,3));
end
% extract first entry from each repeating argument list
inParams = vertcat(Exr,Eyr,Ezr,rowLabel);
repeatingParams = Eslice(inParams,nstart);

% append lineout angles if appropriate
if isfield(options,'lineangx')
	repeatingParams = {repeatingParams{:},'lineangx',options.lineangx(nstart)};
end
if isfield(options,'lineangy')
	repeatingParams = {repeatingParams{:},'lineangy',options.lineangy(nstart)};
end
if isfield(options,'lineangz')
	repeatingParams = {repeatingParams{:},'lineangz',options.lineangz(nstart)};
end

% initialize FieldCrossRender with first entries
F = FieldCrossRender(varlengthslice(x,nstart),varlengthslice(y,nstart),...
	repeatingParams{:}, options.renderParams{:}, paramVal=paramVals(:,nstart));

if isfield(options,'windowName')
	F.fig.Name = sprintf(options.windowName+" [%d]",paramVals(1,n),nstart);
end

% interactive: use arrow keys to switch between frames
if isfield(options,'live') && options.live
	F.fig.UserData = nstart;
	F.fig.KeyReleaseFcn = {@slide,options,F,x,y,Exr,Eyr,Ezr,rowLabel};
% non-interactive: print series to video file
else
	mkdir("figures/"+options.movieName)
	for n = nstart:length(paramVals)
		if isfield(options,'lineangx')
			F.lineangx = options.lineangx(n);
		end
		if isfield(options,'lineangy')
			F.lineangy = options.lineangy(n);
		end
		if isfield(options,'lineangz')
			F.lineangz = options.lineangz(n);
		end
		repeatingParams = Elistslice({Exr,Eyr,Ezr,rowLabel},n);
		F.Render(varlengthslice(x,n),varlengthslice(y,n),...
			repeatingParams{:},paramVals(:,n));
		saveas(F.fig,"figures/"+options.movieName+"/"+num2str(n,"%03d")+".tif");
		fprintf("render n=%d\n",n);
	end
end

function slide(src,event,options,F,x,y,Exr,Eyr,Ezr,rowLabel)
	n = src.UserData;
	switch event.Key
		case {'leftarrow','uparrow','k'}
			if n>1
				n = n-1;
			else
				return;
			end
		case {'rightarrow','downarrow','j'}
			if n<length(paramVals)
				n = n+1;
			else
				return;
			end
		otherwise
			return;
	end
	fprintf("n=%d\n",n);
	if isfield(options,'lineangx')
		F.lineangx = options.lineangx(n);
	end
	if isfield(options,'lineangy')
		F.lineangy = options.lineangy(n);
	end
	if isfield(options,'lineangz')
		F.lineangz = options.lineangz(n);
	end
	repeatingParams = Elistslice({Exr,Eyr,Ezr,rowLabel},n);
	F.Render(varlengthslice(x,n),varlengthslice(y,n),...
		repeatingParams{:},options.paramVals(:,n));
	F.fig.Name = "theta="+string(options.paramVals(n))+" ["+string(n)+"]";
	src.UserData = n;
end
end

