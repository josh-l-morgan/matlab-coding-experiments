
function[sFields nFields] = makeRandTexture(fSize,passDir,passExp)
%%Generate field with size fSize x fSize. second var = 'none', 'low', or
%%'high'. passExp


if ~exist('passDir','var')
    passDir = 'none';
end
if ~exist("passExp",'var')
    passExp = 2;
end



e1 = 2.7183;
D = ones(fSize*2+1);
[y x] = find(D>0);
D(:) = sqrt((y-fSize).^2 + (x-fSize).^2);
sigs = 2.^[1:ceil(log2(fSize))];
nFields = zeros(fSize,fSize,length(sigs));
for i = 1:length(sigs)
    eField1 = rand(fSize);
    eField2 = repmat(repmat(eField1,[1 3]),[3,1]);
    kern = e1.^(-D.^2/(2*sigs(i)^2));
    kernEdge = kern(1,fSize);
    kern = max(0,kern-kernEdge);
    kern = kern/sum(kern(:));
    eD = conv2(eField2,kern,'same');
    eD = eD(fSize+1:fSize+fSize,fSize+1:fSize+fSize);
    eD = eD/std(eD(:));
    nFields(:,:,i) = eD;
end

if ~strcmp(passDir,'none')
    if strcmp(passDir,'high')
        warpFreq(1,1,:) = [size(nFields,3):-1:1];
    else
        warpFreq(1,1,:) = [1:size(nFields,3)];
    end
    warpFreq = (warpFreq/max(warpFreq(:))).^passExp;
    warpFields = nFields .* repmat(warpFreq,[fSize fSize 1]);
    sFields = sum(warpFields,3);
else
    sFields = sum(nFields,3);
end

sFields = sFields-min(sFields(:));
sFields = sFields/max(sFields(:));
%image(sFields * 256/max(sFields(:)));
