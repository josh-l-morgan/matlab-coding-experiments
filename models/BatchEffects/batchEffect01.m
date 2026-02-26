
reps = 100;

%%Source
s(1).mean = 10;
s(1).std = 3;

%%Detector
d(1).mean = 0;
d(1).std = 3;

%%Batch
b(1).mean = 0;
b(1).std = 3;
b(1).batchNum = 4;
b(1).batchNumVar = 2;
b(1).batchSizeVarFrac = .5; %Fraction of ns that are randomly assigned to batches

e(1).n = 44;

for r = 1:reps
    en = 1; sn = 1; dn = 1; bn = 1;
    n = e(en).n;
    
    %%Distribute batches
    batchNum = max(1,round(b(bn).batchNum + randn * b(bn).batchNumVar));
    batchNum = min(batchNum,n);
    batchCol = jet(batchNum) * .8 + .2;
    randBatch = max(1,ceil(rand(n,1)*batchNum));
    regBatch = repmat([1:batchNum],[1 ceil(n/batchNum)]);
    regBatchNum = ceil(n*b(bn).batchSizeVarFrac);
    randBatch(1:regBatchNum) = regBatch(1:regBatchNum);
    batchVar = randn(batchNum,1) * b(bn).std + b(bn).mean;
    sampleB = batchVar(randBatch);

    sampleS = randn(n,1) * s(sn).std + s(sn).mean;
    sampleD = randn(n,1) * d(dn).std + d(dn).mean;
    sampleB = randn(n,1) * b(bn).std + b(bn).mean;

    sampleO = sampleS + sampleD + sampleB;

    if 1
        clf
        disp(sprintf('Batch Number = %d',batchNum))
        swp = swarmchart(ones(n,1),sampleO,'MarkerEdgeColor',[0 0 0]);
        swp.CData = batchCol(randBatch,:);
        swp.MarkerFaceColor = 'flat';
        pause
    end

end






