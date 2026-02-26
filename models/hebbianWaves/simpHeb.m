
if 1

newCon = 1;
fsize = 50;
fsize2 = 50;
thresh = 200;
tooMuch = 256;
sig = 10; %initial gaussan spread
axPower = 3;% maximum output of axon (times max con weight) (minimum divergence)
minSyn = 0;
startGain = 2; %start targ cell gain
displayFreq = 100;


synExpense = 0.01; %cost of syn being active;
propReward = 0.003;
propPunish = 0.003;
fireReward = 0.005;
firePunish = 0.005;
spreadDist = 4;
spreadMag = 0.01; %0.01
spreadFreq = .1; %0.1


if newCon
%% make field
startR = 1;
homeoTime = 500;

cent = fsize/2+.5;
field = ones(fsize);
[y x] = find(field);
dists = sqrt((cent-y).^2 + (cent-x).^2);
field(dists>(fsize/2))=0; %make a circle
[y x] = find(field);
ind = find(field);

inNum = length(y);

%% make field2

cent2 = fsize2/2+.5;
field2 = ones(fsize2);
[y2 x2] = find(field2);
dists2 = sqrt((cent2-y2).^2 + (cent2-x2).^2);
field2(dists2>(fsize2/2))=0;
[y2 x2] = find(field2);
ind2 = find(field2);

outNum = length(y2);
gain = ones(1,outNum) * startGain; %targ cell gain

dendPower = axPower * inNum/outNum;

%%Post cell to post cell distance based connectivity matrix
con2 = zeros(outNum,outNum);
for i = 1:length(ind2)
    
    con2(i,:) = sqrt((y2-y2(i)).^2 + (x2 - x2(i)).^2);
    
end
con2 = normpdf(con2,0,spreadDist);
con2 = con2/max(con2(:));

blank = sub2ind([outNum outNum],1:outNum,1:outNum);
con2(blank) = 0;


%%
fScale = fsize2/fsize;
autoStim = field * 0;
autoStim2 = field * 0;
oldAutoStim2 = field * 0;
axProbe = find((y == round(fsize/2)) & ( x == round(fsize/2)),1);
dendProbe = find((y2 == round(fsize2/2)) & ( x2 == round(fsize2/2)),1);
memAutoStim2 = []; mc = 0;
tic
%% starting connectivity


dists = zeros(inNum,outNum);
fScale = fsize2/fsize;
for d = 1:outNum
    dists(:,d) = sqrt((y2(d)-y*fScale).^2 + (x2(d)-x*fScale).^2);
end

%pCon = normpdf(dists,0,sig);
%p = p/max(p(:));
pCon = dists<sig;
pCon = pCon./max(double(pCon(:)));
rCon = rand(inNum,outNum);
rCon2 = rand(inNum,outNum);
con = pCon.*rCon;
%con(rCon2<.9) = 0;

con(con<minSyn) = 0;
con(con>1) = 1;
normAx = con./repmat(sum(con,2),[1 size(con,2)])* axPower;
normAx(isnan(normAx)) = 0;
con = normAx; %ax output = 1;
normDend = (con./repmat(sum(con,1),[size(con,1),1])* dendPower);
normDend(isnan(normDend)) = 0;
con = normDend; %ax output = 1;
con(con<minSyn) = 0;
con(con>1) = 1;

%%simple
if 0
    con = con*0;
    con(axProbe,dendProbe) = 1;
end

else% if newCon
   startR = r;  
end

%%
colormap jet(256)
subplot(2,2,2)
image(field*100);
subplot(2,2,4)
image(field2*100);
subplot(2,2,2)
image(con*100);
startCon = con;


%% wave
wave = field*0;
waveHist = field*0;
%kern = [0 1 0; 1 1 1;0 1 0];
kern = [1 1 1; 1 1 1;1 1 1];

% homeo
driveHist = zeros(homeoTime,outNum);
threshTrace = zeros(1,outNum);


    
end

%% repeat
reps = 100000;

for r = startR:reps
    
    %% Get stats
    distCon = dists.*(con/sum(con(:)));
    recDistCon(r) = sum(distCon(:));
    
    syn =   repmat(x2',[inNum 1]) .* con;
    driveXAx = sum(syn,2)./sum(con,2);
    difSynX = abs(syn-repmat(driveXAx,[1 outNum])).* con;
    syn =   repmat(y2',[inNum 1]) .* con;
    driveYAx = sum(syn,2)./sum(con,2);
    difSynY = abs(syn-repmat(driveYAx,[1 outNum])).* con;
    difSyn = sqrt(difSynY.^2 + difSynX.^2);
    meanDifAx(r) = mean(difSyn(:));
    
    syn =   repmat(x,[1 outNum]) .* con;
    driveXDend = sum(syn,1)./sum(con,1);
    difSynX = abs(syn-repmat(driveXDend,[inNum 1])).* con;
    syn =   repmat(y,[1 outNum]) .* con;
    driveYDend = sum(syn,1)./sum(con,1);
    difSynY = abs(syn-repmat(driveYDend,[inNum 1])).* con;
    difSyn = sqrt(difSynY.^2 + difSynX.^2);
    meanDifDend(r) = mean(difSyn(:));
    
    
    %% stim
    stim = field*0;
    flash = 100;
    if 0
        if rand>.5
            stim(ceil(rand*fsize),:) = flash;
        else
            stim(:,ceil(rand*fsize)) = flash;
        end
    elseif 0
        stim(ceil(mod(r,fsize)+1),:) = flash;
    else
        
        waveHist = waveHist + wave*2;
        
        %fWave = imfilter(wave,kern,'same');
        fWave = imfilter(wave,fspecial('disk',2),'same');
        
        wave = (fWave>0)*flash-(waveHist*flash);
        wave(wave<0) = 0;
        wave(~field)=0;
        %wave(~waveHist) = fWave(~waveHist);
        
        if rand<.5
            wave(ind(ceil(rand*length(ind)))) = flash;
        end
        
        waveHist = waveHist-flash/5;
        waveHist(waveHist<0) = 0;
        
        stim(ind) = fWave(ind);
        
        
        %        subplot(2,2,3)
        %        image(waveHist)
        %        subplot(2,2,4)
        %        image(wave)
        %        subplot(2,2,2)
        %        image(fWave)
        
        
        
    end
    
    %% from stim
    
    act = stim(ind);
    actMat = repmat(act,[1,outNum]);
    %image(actMat)
    syn =   actMat .* con;
    drive = sum(syn,1) .* gain;
    response = field2*0;
    response(ind2) = drive;
    
    oldSyn = actMat .* startCon;
    oldDrive = sum(oldSyn,1) .* gain;
    oldResponse = field2*0;
    oldResponse(ind2) = oldDrive;
    
    fire = drive>=thresh;
    threshTrace = threshTrace * (1- (1/homeoTime));
    threshTrace(threshTrace<0) = 0;
    threshTrace = threshTrace + (fire/homeoTime);
    driveHist = cat(1,driveHist(2:end,:),drive);
    
    
    %% learn
    responseMat = repmat(drive,[inNum 1]);
    threshMat = responseMat>thresh;
    sync = responseMat .* (syn>0);
    
    if 0 % punish syn for being active
        con = con - syn * synExpense;
    end
    
    if 1 %binary reward punish
        hit = (syn>0) & threshMat;
        sum(hit(:))
        con(hit) = con(hit) + fireReward;
        miss = (responseMat>0);% & ~threshMat;
        con(miss) = con(miss) - firePunish;
    end
    
    if 1  %proportional reward puninsh
        con = con + (sync/thresh) * propReward; %reward active syn on active  targ
        con = con - (responseMat/thresh) * propPunish; % punish all synapses
   
    end
    
    if 0
        hit = actMat & threshMat;
        miss = actMat & ~threshMat;
        con(hit) = con(hit) + reward;
        con(miss) = con(miss) - punish;
        
    end
    
    if 0
        con = con + (sync/thresh) * reward; %reward active syn on active  targ
    end
    
    %% Leaky Connections
    
    
%     if 0
%         meanCon2 = mean(sum(con2,1));
%         if rand < spreadFreq
%             addCon = con*0;
%             for i = 1:outNum
%                 copyAx = repmat(con(:,i),[1 outNum]);
%                 spreadDend = repmat(con2(i,:),[outNum 1]);
%                 addCon = addCon + copyAx .* spreadDend;
%             end
%             addCon = addCon * spreadMag/meanCon2;
%             con = con + addCon ;
%         end
%     end
    
    if 1
        addCon = con*0;
        [jumpAx jumpDend] = find((con > (rand(inNum,outNum))) & (rand(inNum,outNum) < spreadFreq));
        for i = 1:length(jumpAx)
            jumpTo = con2(jumpDend(i),:);
            addCon(jumpAx(i),:) = addCon(jumpAx(i),:) + jumpTo .* ...
                con(jumpAx(i),jumpDend(i)) * spreadMag;
        end
        con = con + addCon;
    end
    
    
    %% check var
    
    
    %% normalize
    normRat = 1;
    if 1
        
        con(con<minSyn) = 0;
        con(con>1) = 1;
        
        normAx = con./(repmat(sum(con,2),[1 size(con,2)])+.001)* axPower;
        normAx(isnan(normAx)) = 0;
        con = (con * (1-normRat)) + (normAx * normRat); %ax output = 1;
        
        normDend = (con./(repmat(sum(con,1),[size(con,1),1] )+ .001)* dendPower);
        normDend(isnan(normDend)) = 0;
        con = (con * (1-normRat)) + (normDend * normRat); %ax output = 1;
    end
    
    
    %% homeostasis
    if r > homeoTime
        homeoGain = .01;
        tooLow = (threshTrace < .01);
        tooHigh = threshTrace > .03;
        gain(tooLow) = gain(tooLow) + homeoGain;
        gain(tooHigh) = gain(tooHigh) - homeoGain;
        gain(gain<(startGain/10)) = startGain/10;
        gain(gain>(startGain*10)) = startGain*10;

    end
    
    
    
    %% Grow connectivity
    %con(responseMat>tooMuch) = con(responseMat>tooMuch) * .99;
    %con = con + .001;
    %rCon = rand(inNum,outNum);
    %con(rCon <.01) = con(rCon <.01) +  startCon(rCon <.01);
    if 1
        rCon = rand(inNum,outNum);
        addCon = (pCon>0) .* rCon;
        con(addCon > .999) = con(addCon > .999) +.01;
    end
    
    
    %% Map RF
    
    if 0
    memProbeStim = field2*0;
    for i = 1:10000
        probeCon = con(:,dendProbe);
        probeAct = rand(inNum,1).^10;
        probeSyn =   probeAct .* probeCon;
        probeDrive = sum(probeSyn,1) .* gain(dendProbe);
        probeStim = field2*0;
        probeStim(ind) = probeAct;
        memProbeStim = memProbeStim + probeStim * probeDrive;
    end
    image(memProbeStim * 256/max(memProbeStim(:)));
    end
    
%     showIn = field * 0;
%     showIn(ind) = con(:,dendProbe);
%     image(showIn * 250);
    
    
    %% display
            memAutoNum = 1000;

       autoStim = autoStim+stim*act(axProbe);
    %    autoStim2 = (autoStim2+stim * fire(dendProbe)) * 0.999;
    autoStim2 = (autoStim2 + stim * drive(dendProbe)) * (1-1/memAutoNum);
    oldAutoStim2 = (oldAutoStim2 + stim * oldDrive(dendProbe)) * (1-1/memAutoNum);

    if ~mod(r,100)
        toc
        tic
    end
    
    if ~mod(r,displayFreq) | (r == 1)    
    subplot(3,5,1)
    image(field*10+stim*3);
    subplot(3,5,6)
    image(response)%*256/max(response(:)))
    subplot(3,5,11)
    image(oldResponse)%*256/max(oldResponse(:)))
    
    
    subplot(3,5,3)
    showOut = field2 * 0;
    showOut(ind2) = con(axProbe,:);
    image(showOut * 256/max(showOut(:)));
     hold on
            scatter(x(axProbe),y(axProbe))
            hold off

    
    
    
    subplot(3,5,8)
    if ~mod(r,1000)
        showK = randperm(outNum,10);
        for i = 1: length(showK)
            tempProbe = showK(i);
            showIn = field * 0;
            showIn(ind) = con(:,tempProbe);
            image(showIn * 256/max(showIn(:)));
            hold on
            scatter(x2(tempProbe),y2(tempProbe),'+','w')
            hold off
            pause(.1)
        end
    end
    showIn = field * 0;
    showIn(ind) = con(:,dendProbe);
    image(showIn * 256/max(showIn(:)));
     hold on
     scatter(x2(dendProbe),y2(dendProbe),'+','w')
     hold off
            
    subplot(3,5,13);
    showIn = field * 0;
    showIn(ind) = startCon(:,dendProbe);
    image(showIn * 256/max(showIn(:)));
    
    
        %      subplot(3,3,6)
        %     image((response>thresh)*1000)
        %     subplot(3,3,5)
        %     image(driveHist)
        
        %     subplot(6,3,9)
        %     plot(threshTrace)
        %     ylim([0 1.1])
        %     subplot(6,3,12)
        %     plot(gain)
        subplot(6,5,24)
        plot(recDistCon);
        ylim([0 max(recDistCon)+.1])
        
        subplot(6,5,29)
        plot(meanDifAx,'r')
        hold on
        plot(meanDifDend,'g')
        hold off
       
        
        subplot(3,5,9)
        checkCon = 25;
        sortCon = sort(con,'descend');
        meanCon = mean(sortCon,2);
        bar(sortCon(1:checkCon,dendProbe));
        hold on
        scatter([1:checkCon],meanCon(1:checkCon),'r','d','filled');
        hold off
        ylim([0 max(meanCon)+.1])
        title('axon convergence')
        
             
        subplot(3,5,4)
        sortCon = sort(con','descend');
        meanCon = mean(sortCon,2);
        bar(sortCon(1:checkCon,axProbe));
        hold on
        scatter([1:checkCon],meanCon(1:checkCon),'r','d','filled');
        hold off
        ylim([0 max(meanCon)+.1])
        title('axon divergence')
        
        subplot(3,5,2)
        image(autoStim * 256/(max(autoStim(:))+.01))
        hold on
        scatter(x(axProbe),y(axProbe),'+','w')
        hold off
        
        subplot(3,5,7)
        image(autoStim2 * 256/(max(autoStim2(:))+.01))
        hold on
        scatter(x2(dendProbe),y2(dendProbe),'+','w')
        hold off
        
         subplot(3,5,12)
        image(oldAutoStim2 * 256/(max(oldAutoStim2(:))+.01))
        hold on
        scatter(x2(dendProbe),y2(dendProbe),'+','w')
        hold off
        
        
        subplot(3,5,5)
        
        aCol = [x/fsize  y/fsize (fsize - mean([y x],2))/fsize];
        dCol = [x2/fsize2  y2/fsize2 (fsize2 - mean([y2 x2],2))/fsize2];
        
        for c = 1:3
            actC = aCol(:,c);
            actMatC = repmat(actC,[1,outNum]);
            synC =   actMatC .* con;
            driveC = sum(synC,1) ;
            responseC = field2*0;
            responseC(ind2) = driveC;
            dendCol(:,:,c) = responseC;
            
            sourceChan = field*0;
            sourceChan(ind) = actC;
            sourceCol(:,:,c) = sourceChan;
            
            actC = dCol(:,c)';
            actMatC = repmat(actC,[inNum 1]);
            synC =   actMatC .* con;
            driveC = sum(synC,2) ;
            responseC = field*0;
            responseC(ind) = driveC;
            axCol(:,:,c) = responseC;
            
            
        end
        image(uint8(axCol*256/max(axCol(:))))
        hold on
        %scatter(driveXAx,driveYAx,'.','k')
        hold off
        title('axon to dend accuracy')

        subplot(3,5,10)
        image(uint8(dendCol*256/max(dendCol(:))))
        hold on
        % scatter(driveXDend,driveYDend,'.','k')
        hold off 
        title('dend to axon accuracy')

        subplot(3,5,15)
        image(uint8(sourceCol*256/max(sourceCol(:))))
        title('source axon color map')
        
    
    
    end %periodic update
    pause(.001)
    
end




















