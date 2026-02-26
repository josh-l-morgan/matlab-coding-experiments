function[vecPush] = forceDifVec(force,pDif,sumDif);

if ~exist('sumDif')
    sumDif = sum(pDif,3);
end


%pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]);

pPush = pDif .* repmat(force./sumDif,[1 1 3]);
pPush(isnan(pPush)) = 0;
vecPush = squeeze(sum(pPush,2));