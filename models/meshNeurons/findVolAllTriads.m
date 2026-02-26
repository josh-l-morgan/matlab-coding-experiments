function[triads monads] = findVolAllTriads(con);

num = size(con,1);
binCon1 = con + con'; % binary matrix
binCon2 = permute(binCon1,[1 3 2]); % binary matrix shifted
binCon3 = permute(binCon1,[3 2 1]); % binary matrix shift
binConV = repmat(binCon1,[1 1 num]) .* repmat(binCon2,[1 num 1]) .* repmat(binCon3,[num 1 1]);  %3D matrix of secondary connections (Y to X and X to Z)
binInd = find(binConV>0);
[tY tX tZ] = ind2sub(size(binConV),binInd);
triads = [tY tX tZ];

inTriad = sum(binConV,3);
notTriad = con &~(inTriad>0);
[eY eX] = find(notTriad);
monads = [eY eX];