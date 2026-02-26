function[fvs] = blobSurf(bodyLengths,bodyRad);
%%Get blob surfaces for different lengths



%% Set variables
if ~exist('bodyLengths','var')
    bodyLengths = [0:100];
end
if ~exist('bodyRad','var')
    bodyRad = 5;
end
headRad = .1;

%% Up sample
upSamp = 8;
bodyLengths = bodyLengths * upSamp;
bodyRad = bodyRad * upSamp;
headRad = headRad * upSamp;

%% Adjust for variables
radVar = max(1,bodyRad-1-headRad);
vSize = ceil(max(bodyLengths)*2+bodyRad*4+10);
bodyPos = round([bodyRad+10,vSize/2,vSize/2]);
neckStep = .1;
vol = zeros(vSize,vSize,vSize);
e1 = 2.7183;

%% Make kernal
sig = 1;
kSize = max(11,bodyRad*2+3);
vKern = ones(kSize,kSize,kSize);
ind = find(vKern);
[y x z] = ind2sub(size(vKern),ind);
cKern = kSize/2;
D = sqrt((y-cKern).^2 + (x-cKern).^2 + (z-cKern).^2);

vKern(:) =  e1.^(-D.^2/(2*sig^2));
minKern = vKern(1,round(cKern),round(cKern));
vKern = max(0,vKern-minKern);
vKern = vKern/sum(vKern(:));

%% Run lengths
for i = 1:length(bodyLengths)
    bodyLength = bodyLengths(i);

    %% Draw points
    newYs = [bodyPos(1) bodyPos(1) + [0:neckStep:bodyLength]];
    stepNum = length(newYs);
    rads = (([stepNum:-1:0]./stepNum).^1.6) * radVar + headRad;
    rads(1) = rads(1) + 1;

    vol = vol*0;
    for s = 1:length(newYs)
        dInd =find(D< rads(s));
        [y x z] = ind2sub([kSize kSize kSize],dInd);
        y = y-kSize/2;
        x = x-kSize/2;
        z = z-kSize/2;
        newY = newYs(s);
        inds = sub2ind(size(vol),round(newY+y),...
            round(bodyPos(2)+x),round(bodyPos(3)+z));
        vol(inds) = vol(inds)+1;
    end

    %% Filter spheres
    vol2 = convn(vol>0,vKern,'same');
    if i ==1
        edgeVal = .2;
        vol2 = vol2>=edgeVal;
        conserveVol = sum(vol2(:)>0);
    else
        vals = sort(vol2(:),'descend');
        newThresh = vals(round(conserveVol));
        vol2 = vol2>=newThresh;
    end
    vol2 = vol2 + vol;



    %% Make surface
    fv = isosurface(vol2,0);
    fv.vertices(:,3) = fv.vertices(:,3) - mean(fv.vertices(:,3));
    fv.vertices(:,2) = fv.vertices(:,2) - bodyPos(1);
    fv.vertices(:,1) = fv.vertices(:,1) - mean(fv.vertices(:,1));
    fv.vertices(:,3) = fv.vertices(:,3) * .5;

    vz = fv.vertices(:,3);
    isLow = vz<0;
    minV = min(vz);
    vz = vz/minV;
    vz = abs(vz).^.6;
    vz = vz * minV/3;
    fv.vertices(isLow,3) = vz(isLow);
    fvs{i} = fv;
end

%% DownSamp
for i = 1:length(fvs)
    fvs{i}.vertices = fvs{i}.vertices * 1/upSamp;
end


% 
% for i = 1:length(fvs)
%     cla
%     scatter(fvs{i}.vertices(:,2),fvs{i}.vertices(:,3),'.');
%     pause(.1)
% end





