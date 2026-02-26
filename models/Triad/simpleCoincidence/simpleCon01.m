

clear all
clf

% close all
% figT = figure('position',[1254         502         635         490]);
% figP = figure('position',[1254          15         640         400]);
colormap gray(256)

RGCnum = 3;
LINnum = 2;
TCRnum = 5;


STIMspread = .04;
STIMspeed = 1;
STIMstrength = .5;

RGCspread = .5;
TCRspread = .1;
LINspread = 2;
subLINspread = .1;


delay.RGCtoTCR = 20;
delay.RGCtoSUB = 10;
delay.SUBtoTCR = 20;
delay.SUBtoLIN = 0;
delay.RGC = 1;
delay.SUB = 1;
delay.TCR = 1;
delay.LIN = 1;

recovery.RGC = 2;
recovery.TCR = 2;
recovery.LIN = 2;
recovery.SUB = 2;

noise.RGC = 50;
noise.LIN = 10;
noise.TCR = 0;
noise.SUB = 10;

conScale.RGCtoTCR = 20;
conScale.RGCtoSUB = 5;
conScale.SUBtoTCR = 0;
conScale.SUBtoLIN = 1;
conScale.LINtoSUB = 1;

thresh.RGC = -60;
thresh.TCR = -60;

reps = 1000000;
fsize = 100;
memLength = 100;
imageFreq = 1000;
moveStimFreq = 10;

RGCcent = [1:RGCnum] * fsize/RGCnum - fsize/RGCnum/2;
TCRcent = [1:TCRnum] * fsize/TCRnum - fsize/TCRnum/2;
LINcent = [1:LINnum] * fsize/LINnum - fsize/LINnum/2;

delayRange = [delay.RGCtoTCR + delay.RGC + delay.TCR ...
    delay.RGCtoTCR + delay.RGC + delay.RGCtoSUB + delay.SUBtoTCR + delay.SUB + delay.TCR];

%% Make arbor fields

RGCfield = zeros(RGCnum,fsize);
for i = 1:RGCnum;
    RGCfield(i, (max(round(RGCcent(i)-RGCspread/2*fsize),1)...
        :min(round(RGCcent(i)+RGCspread/2*fsize),fsize))) = 1;
end
RECfield = RGCfield;

TCRfield = zeros(TCRnum,fsize);
for i = 1:TCRnum;
    TCRfield(i, (max(round(TCRcent(i)-TCRspread/2*fsize),1)...
        :min(round(TCRcent(i)+TCRspread/2*fsize),fsize))) = 1;
end


LINfield = zeros(LINnum,fsize);
allSubLINfield = [];
sourceLIN = [];
SUBcent = [];
for i = 1:LINnum;
    LINfield(i, (max(round(LINcent(i)-LINspread/2*fsize),1)...
        :min(round(LINcent(i)+LINspread/2*fsize),fsize))) = 1;
    ls = find(LINfield(i,:));
    subSize = fsize * subLINspread;
    subNum = round(length(ls)/subSize);
    subSize = length(ls)/subNum;
    subLINfield  = zeros(subNum,fsize);
    for s = 1:subNum
        startSub = (s-1)*subSize;
        subLINfield(s,ls(startSub+1:startSub+subSize)) = 1;
        SUBcent = cat(1,SUBcent,startSub+subSize/2);
    end
    allSubLINfield = cat(1,allSubLINfield,subLINfield);
    subSizes(i) = subNum;
    sourceLIN = cat(1,sourceLIN,ones(subNum,1)*i);
end
SUBnum = length(sourceLIN);

spreadField = cat(1,RGCfield,LINfield,TCRfield);
image(spreadField*1000)




%% Make connections

type = [ones(RGCnum,1)*1;ones(TCRnum,1)*2;ones(LINnum,1)*3;ones(sum(subSizes),1)*4];
num = length(type);
colType = repmat(type',[num 1]);
rowType = repmat(type,[1 num]);

cent = [RGCcent'; TCRcent'; LINcent'; SUBcent];
typePos = [4 1 2 3];
typeCol = [0 .5 0;  0 0 1; .5 0 0; 1 0 0];
ypos = typePos(type);


num = length(type);

con = zeros(num);
rgcID = find(type == 1);
tcrID = find(type == 2);
linID = find(type == 3);
subID = find(type == 4);
ypos(type == 4) = ypos(type==4) + (sourceLIN'-1)*1/LINnum;
ypos(type == 3) = ypos(type==3) + ([1:LINnum]-1)*1/LINnum;


for r = 1:RGCnum
    for t = 1:TCRnum
        overlap = sum(RGCfield(r,:) & TCRfield(t,:));
        con(rgcID(r),tcrID(t)) =  con(rgcID(r),tcrID(t)) + overlap;
    end
    
    for s = 1:length(subID)
        overlap = sum(RGCfield(r,:) & allSubLINfield(s,:));
        con(rgcID(r),subID(s)) =  con(rgcID(r),subID(s)) + overlap;
    end
    
end



for s = 1:size(subID)
    source = sourceLIN(s);
    for t = 1:TCRnum
        overlap = sum(allSubLINfield(s,:) & TCRfield(t,:));
        con(subID(s),tcrID(t)) =  con(subID(s),tcrID(t)) + overlap;
    end
    for s2 = 1:length(subID)
        if sourceLIN(s) ~= sourceLIN(s2)
            overlap = sum(allSubLINfield(s,:) & allSubLINfield(s2,:));
            con(subID(s),subID(s2)) =  con(subID(s),subID(s2)) + overlap;
        end
    end
    
    overlap = sum(allSubLINfield(s,:) & LINfield(source,:));
    con(subID(s),linID(source)) =  con(subID(s),linID(source)) + overlap;
    con(linID(source),subID(s)) =  con(linID(source),subID(s)) + overlap;
    
end


%%normalize
typeCon = ((rowType == 1) & (colType == 2));
normCon = con./repmat(sum(typeCon.*con,1),[num 1]);
con(typeCon) = normCon(typeCon);

typeCon = ((rowType == 1) & (colType == 4));
normCon = con./repmat(sum(typeCon.*con,1),[num 1]);
con(typeCon) = normCon(typeCon);

typeCon = ((rowType == 4) & (colType == 2));
normCon = con./repmat(sum(typeCon.*con,1),[num 1]);
con(typeCon) = normCon(typeCon);

con(isnan(con)) = 0;

allFields = cat(1,RGCfield,TCRfield,LINfield,allSubLINfield);

%% Make field elipses
%figure(figT)
clf
axis off
for n = 1:num
    [y x] = find(allFields(n,:));
    eypos = (ypos-1)/4;
    if (type(n) == 3) | (type(n) == 4)
        circHeight = .2/LINnum;
    else
        circHeight = .2; 
    end
    dim = [min(x)/fsize eypos(n) (max(x)-min(x))/fsize circHeight];
    dim(:,[2 4]) = dim(:,[2 4]) * .1;
    dim(:,2) = dim(:,2) + .9
    dims(n,:) = dim;
    
    dims(dims<0) = 0;
    dims(dims>1) = 1;
    
    annotation('ellipse',dim,'color',typeCol(type(n),:),...
        'linewidth',2)

end


%%
RGCin = zeros(RGCnum,1);
SUBin = zeros(SUBnum,1);
LINin = zeros(LINnum,1);
TCRin = zeros(TCRnum,1);
stimField = zeros(1,fsize);

histIN = zeros(num,memLength);
histOUT = zeros(num,memLength);
histSTIM = zeros(fsize,memLength);
spikeAve = zeros(fsize,memLength,TCRnum);
stimPos = 0;
vPos = 0;
addSTIM = histSTIM;

for r = 1:reps
    hold off
    
    %% Generate Stimulus
    if ~mod(r,moveStimFreq)
    if 1
        stimField = stimField * 0;
        
        stimPos = ceil(rand*fsize);
    elseif 0
        stimField = stimField * 0;
        %stimPos = 200-mod(round(r*STIMspeed-1),fsize*2)+1;
        vPos = vPos + randn;
        stimPos = stimPos + vPos;
        vPos(vPos<-3) = -3;
        vPos(vPos>3) = 3;
        stimPos(stimPos<0) = fsize;
        stimPos(stimPos>fsize) = 0;
        %stimPos = ceil(rand * fsize/2);
    end
    end
    
    stimField((max(round(stimPos-STIMspread/2*fsize),1)...
        :min(round(stimPos+STIMspread/2*fsize),fsize))) = ...
        stimField((max(round(stimPos-STIMspread/2*fsize),1)...
        :min(round(stimPos+STIMspread/2*fsize),fsize))) + STIMstrength;
    histSTIM(:,1) = stimField';
    addSTIM = addSTIM + histSTIM';
    
    %% Noise
    RGCin = RGCin + randn(size(RGCin)) * noise.RGC;
    TCRin = TCRin + randn(size(TCRin)) * noise.TCR;
    LINin = LINin + randn(size(LINin)) * noise.LIN;
    SUBin = SUBin + randn(size(SUBin)) * noise.SUB;

    %% Fire from last
    
    RGCout = histIN(rgcID,1+delay.RGC);
    RGCout = RGCout<thresh.RGC;
    RGCin(RGCout) = 20;
    histOUT(rgcID,end) = RGCout;
    
    TCRout = histIN(tcrID,1+delay.TCR);
    TCRout = TCRout<thresh.TCR;
    TCRin(TCRout) = 20;
    histOUT(tcrID,end) = TCRout;
    
    SUBout = histIN(subID,1+delay.SUB) * -1/100;
    histOUT(subID,end) = SUBout;
    
    %% RGC activation
    RGCstim = sum(RECfield .* repmat(stimField,[RGCnum 1]),2);
    RGCin = RGCin - RGCstim;
    RGCin(RGCin<-100) = -100;
    RGCin(RGCin>0) = 0;
    histIN(rgcID,1) = RGCin;
    
    
    
    
    %% RGC to SUB
    typeMatch = (colType == 4) & (rowType == 1);
    actMat = repmat(histOUT(:,1+delay.RGCtoSUB),[1 num]);
    %     if sum(actMat(:))
    %        return
    %     end
    drive = actMat .* con .* typeMatch .* conScale.RGCtoSUB;
    SUBin = SUBin - sum(drive(:,subID),1)';
    SUBin(SUBin<-100) = -100;
    SUBin(SUBin>0) = 0;
    histIN(subID,1) = SUBin;
    
    
    %% RGC to TCR
    typeMatch = (colType == 2) & (rowType == 1);
    actMat = repmat(histOUT(:,1+delay.RGCtoTCR),[1 num]);
    drive = actMat .* con .* typeMatch .* conScale.RGCtoTCR;
    TCRin = TCRin - sum(drive(:,tcrID),1)';
    TCRin(TCRin<-100) = -100;
    TCRin(TCRin>0) = 0;
    histIN(tcrID,1) = TCRin;
    
    %% SUB to TCR
    typeMatch = (colType == 2) & (rowType == 4);
    actMat = repmat(histOUT(:,1+delay.SUBtoTCR),[1 num]);
    drive = actMat .* con .* typeMatch .* conScale.SUBtoTCR;
    TCRin = TCRin + sum(drive(:,tcrID),1)';
    TCRin(TCRin<-100) = -100;
    TCRin(TCRin>0) = 0;
    histIN(tcrID,1) = TCRin;
    
    %% Recover
    RGCin = RGCin + recovery.RGC;
    TCRin = TCRin + recovery.TCR;
    SUBin = SUBin + recovery.SUB;
    
    %% move history
     histIN = circshift(histIN,1,2);
    histOUT = circshift(histOUT,1,2);
    histSTIM = circshift(histSTIM,1,2);
    
    %% Spike triggered average
    if r >100
        spikeAve = spikeAve + repmat(histSTIM,[1 1 TCRnum]) .* ...
            repmat(permute(TCRout,[3 2 1]),[fsize memLength 1]);
    end
    
    
   %% Display
   
   
   if ~mod(r,imageFreq)
    
    %figure(figP)
subplot(10,1,2);
    image(stimField*1000);
    pause(.01)
       
    %figure(figT)
    subplot(10,1,3:6)
    cla
    hold on
    yscale = 300;
    for n = 1:num
        x = cent(n)+ ([1:memLength]-memLength/2)/10;
        plot(x,histIN(n,:)/yscale + ypos(n),'linewidth',2,'color',typeCol(type(n),:));
        plot(x,histOUT(n,:)/yscale*20 + ypos(n),'linewidth',2,'color',typeCol(type(n),:)*.1);
        
        plot([cent(n) cent(n)]-memLength/2/10,[ypos(n) ypos(n)-100/yscale],'linewidth',2,'color','k')
        dim = dims(n,:);
    end
    xlim([-10 fsize + 10])
    ylim([.5 4.5])
    axis off
    pause(.01)
    
   
    
    
    %% spike triggered average
    
    %figure(figP)
    
       
        %image(histSTIM)
        col.TCR = repmat([01 0 0; 0 0 1; 0 1 0; 1 1 0; 0 .5 1; 1 1 0],[10,1]);
        showSpikeAve = zeros(memLength,fsize,3);
        
        for c = 1 : TCRnum
            chan = spikeAve(:,:,c)';
           chan = chan ./ addSTIM;
            chan(isnan(chan)) = 0;
            chan = chan * 200/max(.0001,max(chan(:)));
            chan3 = cat(3,chan * col.TCR(c,1), chan * col.TCR(c,2), chan * col.TCR(c,3));
            showSpikeAve = showSpikeAve + chan3;
        end
        hold off
       
        subplot(10,1,7:8);
        image(uint8(showSpikeAve(1:60,:,:)))
        
        subplot(10,1,9:10)
       
        for c = 1:TCRnum
            chan = spikeAve(:,:,c)';
            chan = chan * 100/max(1,max(chan(:)));
            [y x] = find(chan == max(chan(:)),1);
            ch = chan(y,:);
            plot(1:fsize,ch,'linewidth',3,'color',col.TCR(c,:))
                    hold on

        end
        pause(.01)
    end
end















