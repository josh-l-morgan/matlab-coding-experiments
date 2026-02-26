

if 1
    clear all
    
    newCon = 1;
    fsize = 20;
    fsize2 = 40;
    sig = 10; %initial gaussan spread
    offset = 10; % normaly mistargeting of initial connectivity
    barWidth = 4;
    %maxSpread = 50; %if exists, replaces phasic spreading
    tries = 1;
    
    thresh = 200;
    tooMuch = 256;
    startFrac = .5; %Fraction of initial spread disc that makes synapses
    axPower = .1;% maximum output of axon (times max con weight) (minimum divergence)
    minSyn = 0;
    startGain = 2; %start targ cell gain
    displayFreq = 20;
    saveFreq = 100;
    binPost = 1;
    
    
    %% Phase variables
    phaseLength = [1000 1000 1000 1000];
    reps = sum(phaseLength);

    
    pv(1).synExpense = 0.000; %cost of syn being active;
    pv(1).propReward = 0.001;
    pv(1).propPunish = 0.001;
    pv(1).fireReward = 0.000;
    pv(1).firePunish = 0.000;
    pv(1).spreadDist = 32;
    pv(1).spreadMag = .1; %0.01
    pv(1).spreadFreq = 1; %0.1 relative to strength
    pv(1).spreadNum = 100; %1 number of adjacents axon can spread to
    pv(1).maxSyn = .3;
    
    pv(2).synExpense = 0.000; %cost of syn being active;
    pv(2).propReward = 0.001;
    pv(2).propPunish = 0.001;
    pv(2).fireReward = 0.000;
    pv(2).firePunish = 0.000;
    pv(2).spreadDist = 16;
    pv(2).spreadMag = 0.1; %0.01
    pv(2).spreadFreq = 1; %0.1
    pv(2).spreadNum = 20; %0.1
    pv(2).maxSyn = .3;
        
    pv(3).synExpense = 0.000; %cost of syn being active;
    pv(3).propReward = 0.001;
    pv(3).propPunish = 0.001;
    pv(3).fireReward = 0.000;
    pv(3).firePunish = 0.000;
    pv(3).spreadDist = 2;
    pv(3).spreadMag = .5; %0.01
    pv(3).spreadFreq = 1; %0.1
    pv(3).spreadNum = 5; %0.1
    pv(3).maxSyn = .3;
        
    pv(4).synExpense = 0.000; %cost of syn being active;
    pv(4).propReward = 0.001;
    pv(4).propPunish = 0.001;
    pv(4).fireReward = 0.001;
    pv(4).firePunish = 0.001;
    pv(4).spreadDist = 1;
    pv(4).spreadMag = 0.1; %0.01
    pv(4).spreadFreq = 1; %0.1
    pv(4).spreadNum = 1; %0.1
    pv(4).maxSyn = 1;
    
    
    countDown = 0;
    phase = 0;
    
    
    if ~newCon
        
        if exist('r','var')
            startR = r;
        else
            startR = 1;
        end
        
        phaseLength = startR + 10000000;
        pv(1).synExpense = 0.000; %cost of syn being active;
        pv(1).propReward = 0.000;
        pv(1).propPunish = 0.000;
        pv(1).fireReward = 0.000;
        pv(1).firePunish = 0.000;
        pv(1).spreadDist = 1;
        pv(1).spreadMag = 0.0; %0.01
        pv(1).spreadFreq = 0; %0.1
        
        countDown = 0;
        phase = 0;
        
    else
        
        
        %% make field
        startR = 1;
        homeoTime = 500;
        
        cent = fsize/2+.5;
        field = ones(fsize);
        [y, x] = find(field);
        dists = sqrt((cent-y).^2 + (cent-x).^2);
        field(dists>(fsize/2))=0; %make a circle
        [y, x] = find(field);
        ind = find(field);
        
        inNum = length(y);
        
        %% make field2
        
        cent2 = fsize2/2+.5;
        field2 = ones(fsize2);
        [y2, x2] = find(field2);
        dists2 = sqrt((cent2-y2).^2 + (cent2-x2).^2);
        field2(dists2>(fsize2/2))=0;
        [y2, x2] = find(field2);
        ind2 = find(field2);
        
        outNum = length(y2);
        gain = ones(1,outNum) * startGain; %targ cell gain
        
        dendPower = axPower * inNum/outNum;
        
        %%Post cell to post cell distance based connectivity matrix
        con2dists = zeros(outNum,outNum);
        for i = 1:length(ind2)
            con2dists(i,:) = sqrt((y2-y2(i)).^2 + (x2 - x2(i)).^2);
            
        end
        con2 = normpdf(con2dists,0,pv(1).spreadDist);
        con2 = con2/max(con2(:));
        blank = sub2ind([outNum outNum],1:outNum,1:outNum);
        con2(blank) = 0;
        
        
        %% memories
        C = fsize2/fsize;
        autoStim = field * 0;
        autoStim2 = field * 0;
        oldAutoStim2 = field * 0;
        axProbe = find((y == round(fsize/2)) & ( x == round(fsize/2)),1);
        dendProbe = find((y2 == round(fsize2/2)) & ( x2 == round(fsize2/2)),1);
        memAutoStim2 = []; mc = 0;
        recDistCon = zeros(1,reps);
        meanDifAx  = zeros(1,reps);
        meanDifDend  = zeros(1,reps);
        
        saveCon = zeros(inNum,outNum,ceil(reps/ saveFreq)+1);
        
        tic
        %% starting connectivity
        
        
        dists = zeros(inNum,outNum);
        fScale = fsize2/fsize;
        ry = (y - .5) * fScale; %- fScale/2;
        rx = (x - .5) * fScale;% - fScale/2;
        ry2 = y2 + rand(length(y2),1)*offset*2-offset;
        rx2 = x2 + rand(length(x2),1)*offset*2-offset;
       
        for d = 1:outNum
            dists(:,d) = sqrt((ry2(d)-ry).^2 + (rx2(d)-rx).^2);
        end
        
        %pCon = normpdf(dists,0,sig);
        %p = p/max(p(:));
        minDist = min(dists,[],2);
        dists = dists - repmat(minDist,[1 outNum]);
        pCon = dists<sig;
        %pCon = pCon./repmat(max(double(pCon),[],2),[1 outNum]);
        rCon = rand(inNum,outNum) < startFrac;
        rCon2 = rand(inNum,outNum);
        con = pCon .* rCon .* rCon2;
        %con(rCon2<.9) = 0;
        
        
        
        %%simple
        if 0
            con = con*0;
            con(axProbe,dendProbe) = 1;
        end
        
        startCon = con;
        
    end
    
    %%
    colormap jet(256)
    subplot(2,2,2)
    image(field*100);
    subplot(2,2,4)
    image(field2*100);
    subplot(2,2,2)
    image(con*100);
    saveCon(:,:,1) = startCon;
    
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
for t = 1:tries
    phase = 0;
for r = startR:reps
    
    %% set phase variables
    countDown = countDown -1;
    if countDown < 1
        phase = phase+1
        usePhase = pv(phase)
        countDown = phaseLength(phase);
        
        synExpense = pv(phase).synExpense ; %cost of syn being active;
        propReward = pv(phase).propReward;
        propPunish = pv(phase).propPunish ;
        fireReward = pv(phase).fireReward;
        firePunish = pv(phase).firePunish;
        spreadDist = pv(phase).spreadDist;
        spreadMag = pv(phase).spreadMag; %0.01
        spreadFreq = pv(phase).spreadFreq; %0.1
        spreadNum = pv(phase).spreadNum;
        maxSyn = pv(phase).maxSyn;
        
        
        
        %% readjust for phase
        con2 = normpdf(con2dists,0,pv(phase).spreadDist);
        con2 = con2/max(con2(:));
        con2(con2<.5) = 0;
        con2 = con2dists < spreadDist;
        %spreadFrac = spreadNum/mean(sum(con2,2));
        
    end
    
    %% change var for r
    if exist('maxSpread','var')
        %rStep = mod(r,300) * reps/300;
        rStep = r;
        spreadDist = maxSpread * (reps-rStep)/reps;
        con2 = normpdf(con2dists,0,spreadDist);
%         con2 = con2/max(con2(:));
%         con2(con2<.5) = 0; %full width half max
        %con2 = con2dists < spreadDist;
        %spreadFrac = spreadNum/mean(sum(con2,2));
    end
        
    %% Get stats
    distCon = dists.*(con/sum(con(:)));
    recDistCon(r) = sum(distCon(:));
    recSpreadDist(r) = spreadDist;
    
    
    rm3 = repmat(x2',[inNum 1]);
    syn =  rm3  .* con;
    driveXAx = sum(syn,2)./sum(con,2);
    rm4 = repmat(driveXAx,[1 outNum]);
    difSynX = abs(syn - rm4) .* con;
    rm5 = repmat(y2',[inNum 1]);
    syn =   rm5 .* con;
    driveYAx = sum(syn,2)./sum(con,2);
    rm6 = repmat(driveYAx,[1 outNum]);
    difSynY = abs(syn-rm6).* con;
    difSyn = sqrt(difSynY.^2 + difSynX.^2);
    meanDifAx(r) = mean(difSyn(:));
    
    rm13 = repmat(x,[1 outNum]);
    syn =  rm13  .* con;
    driveXDend = sum(syn,1)./sum(con,1);
    rm7 = repmat(driveXDend,[inNum 1]);
    difSynX = abs(syn-rm7).* con;
    rm8 = repmat(y,[1 outNum]);
    syn =  rm8  .* con;
    driveYDend = sum(syn,1)./sum(con,1);
    rm9 = repmat(driveYDend,[inNum 1]);
    difSynY = abs(syn-rm9).* con;
    difSyn = sqrt(difSynY.^2 + difSynX.^2);
    meanDifDend(r) = mean(difSyn(:));
    
    errDend(r) = mean(sqrt((driveXDend'-(x2/fScale)).^2 + (driveYDend' - (y2/fScale)).^2));
    errAx(r) = mean(sqrt((driveXAx-(x*fScale)).^2 + (driveYAx - (y*fScale)).^2));
    
    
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
    
    if 1 % punish syn for being active
        con = con - syn * synExpense;
    end
    
    if 1 %binary reward punish
        hit = (syn>0) & threshMat;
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
    
    %% Lateral spread
    
        
    if 0 %subset
        addCon = con*0;
        [jumpAx, jumpDend] = find(((con/maxSyn) > (rand(inNum,outNum))) & ...
            (rand(inNum,outNum) < spreadFreq));
        useJump = randperm(length(jumpAx),length(jumpAx));
        for i = 1:length(useJump)
            t = useJump(i);
            jumpTo = con2(jumpDend(t),:);
            addCon(jumpAx(t),:) = addCon(jumpAx(t),:) + ... 
                jumpTo .* ... %adjacency probability
                con(jumpAx(t),jumpDend(t)).* ... % source connection
                (rand(1,outNum)< spreadFrac) * ...% random selection
                spreadMag;
        end
        con = con + addCon;
    end
    
        if 1 %subset
        addCon = con*0;
        [jumpAx, jumpDend] = find(((con/maxSyn) > (rand(inNum,outNum))) & ...
            (rand(inNum,outNum) < spreadFreq));
        useJump = randperm(length(jumpAx),length(jumpAx));
        for i = 1:length(useJump)
            t = useJump(i);
            [p jumpTo] = sort((con2(jumpDend(t),:) .* rand(1,outNum) ),'descend'); 
            jumpToI = jumpTo(1:min(spreadNum,length(jumpTo)));
            addCon(jumpAx(t),jumpToI) = addCon(jumpAx(t),jumpToI) + ... 
                con(jumpAx(t),jumpDend(t)) * spreadMag;
        end
        con = con + addCon;
    end
    
    %% check var
    
    
    %% normalize
    normRat = 1;
    if 1
        
        con(con<minSyn) = 0;
        con(con>maxSyn) = maxSyn;
        
        rm11 = (repmat(sum(con,2),[1 size(con,2)])+.001);
        normAx = con./rm11 * axPower;
        normAx(isnan(normAx)) = 0;
        con = (con * (1-normRat)) + (normAx * normRat); %ax output = 1;
        
        rm12 = (repmat(sum(con,1),[size(con,1),1] )+ .001);
        normDend = (con./rm12 * dendPower);
        normDend(isnan(normDend)) = 0;
        con = (con * (1-normRat)) + (normDend * normRat); %ax output = 1;
        con(isnan(con)) = 0;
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
    if 0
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
    
    %% Save
    if ~mod(r,saveFreq) | (r == 1) | (r == reps)
        saveCon(:,:,ceil(r/saveFreq)+1) = con;
        
    end
    
    %% display
    memAutoNum = 1000;
    
    autoStim = autoStim+stim*act(axProbe);
    %    autoStim2 = (autoStim2+stim * fire(dendProbe)) * 0.999;
    autoStim2 = (autoStim2 + stim * drive(dendProbe)) * (1-1/memAutoNum);
    oldAutoStim2 = (oldAutoStim2 + stim * oldDrive(dendProbe)) * (1-1/memAutoNum);
    
    if ~mod(r,100) | (r == reps)
        toc
        tic
    end
    
    
    
    subplot(3,5,3)
    showOut = field2 * 0;
    showOut(ind2) = con(axProbe,:);
    image(showOut * 256/max(showOut(:)));
    hold on
    scatter(round(rx(axProbe)),round(ry(axProbe)),'+','w')
    hold off
    pause(.1)
    
    
    
    if ~mod(r,displayFreq) || (r == 1) || (r == reps)
        
        subplot(3,5,1)
        image(field*10+stim*3);
        
        subplot(3,5,6)
        image(response * 256/max(response(:)));
        
        subplot(3,5,11)
        image(oldResponse * 256/max(oldResponse(:)));
        
        
        subplot(3,5,3)
        showOut = field2 * 0;
        showOut(ind2) = con(axProbe,:);
        image(showOut * 256/max(showOut(:)));
        hold on
        scatter(round(rx(axProbe)),round(ry(axProbe)*fScale),'+','w')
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
        scatter(round(x2(dendProbe))/fScale,round(y2(dendProbe)/fScale),'+','w')
        hold off
        
        subplot(3,5,13);
        showIn = field * 0;
        showIn(ind) = startCon(:,dendProbe);
        image(showIn * 256/max(showIn(:)));
        hold on
        scatter(round(x2(dendProbe)/fScale),round(y2(dendProbe)/fScale),'+','w')
        hold off
        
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
        %
        plot(errAx,'g')
        hold on
        plot(errDend,'b')
        plot(recDistCon(1:r),'r');
        plot(recSpreadDist(1:r),'k');
        hold off
        ylim([0 max([recDistCon(:); recSpreadDist(:)])+.1])
        
        subplot(6,5,29)
        plot(meanDifAx(1:r),'g')
        hold on
        plot(meanDifDend(1:r),'b')
        hold off
        
        
        subplot(3,5,9)
        checkCon = min(25,inNum);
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
        scatter(round(x2(dendProbe)/fScale),round(y2(dendProbe)/fScale),'+','w')
        hold off
        
        subplot(3,5,12)
        image(oldAutoStim2 * 256/(max(oldAutoStim2(:))+.01))
        hold on
        scatter(x2(axProbe),y2(axProbe),'+','w')
        hold off
        
        
        subplot(3,5,5)
        
        aCol = [x/fsize  y/fsize (fsize - mean([y x],2))/fsize];
        aCol = aCol .* repmat(mod(round(x/barWidth),2)>0,[1 3]);
        
        dCol = [x2/fsize2  y2/fsize2 (fsize2 - mean([y2 x2],2))/fsize2];
        dCol = dCol .* repmat(mod(round(x2/barWidth/fScale),2)>0,[1 3]);
        
        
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
            
            actC = aCol(:,c);
            actMatC = repmat(actC,[1,outNum]);
            synC =   actMatC .* startCon;
            driveC = sum(synC,1) ;
            responseC = field2*0;
            responseC(ind2) = driveC;
            oldDendCol(:,:,c) = responseC;
            
            
        end
        image(uint8(axCol*256/max(axCol(:))))
        hold on
        %scatter(driveXAx,driveYAx,'.','k')
        hold off
        title('axon to dend accuracy')
        
        subplot(3,5,10)
        
        image(uint8(dendCol*256/max(dendCol(:))))
        %image(uint8(imresize(dendCol*256/max(dendCol(:)),(1/binPost))))
        hold on
        % scatter(driveXDend,driveYDend,'.','k')
        hold off
        title('dend to axon accuracy')
        
        subplot(3,5,15)
        image(uint8(oldDendCol*256/max(oldDendCol(:))))
        title('source axon color map')
        
        subplot(3,5,12)
        image(uint8(sourceCol*256/max(sourceCol(:))))
        title('source axon color map')
        
    end %periodic update
    pause(.001)
    
end %repeat

end %try again




if 0
    figure
    %%
    divs = 10;
    % while 1
    
    subplot(2,divs+2,1)
    
    image(uint8(sourceCol*256/max(sourceCol(:))))
    
    used = sum(sum(saveCon,1),2);
    last = find(used>0);
    last = last(end);
    
    showSave = [1 round([1:(divs-1)]*(last/divs)) last]
    for i = 1:length(showSave)
        
        showCon = saveCon(:,:,showSave(i));
        for c = 1:3
            actC = aCol(:,c);
            actMatC = repmat(actC,[1,outNum]);
            synC =   actMatC .* showCon;
            driveC = sum(synC,1) ;
            responseC = field2*0;
            responseC(ind2) = driveC;
            dendCol(:,:,c) = responseC;
            
        end
        subplot(2,divs+2,i+1)
        
        image(uint8(dendCol*256/max(dendCol(:))))
        title(sprintf('%d',showSave(i)*saveFreq))
        
        subplot(2,divs+2,divs+2+i+1)
        image(uint8(imresize(dendCol*256/max(dendCol(:)),(1/binPost))))
        
        hold on
        % scatter(driveXDend,driveYDend,'.','k')
        hold off
        pause(.1)
        i
    end
    %  end
    %%
end
















