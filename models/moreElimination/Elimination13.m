%%Model of nmj development with potential regulation of stability
%%Josh Morgan

%{
Notes:
    Probability of retraction =
    retractionRate
    +(arbor fraction * sizePunish)
    - (occupation fraction * occupationReward)
    + (competative difference from junction mean * competative effect size)

potential future additions:
    display activity rings
    pair matching fitness.
    Vary starting conditions
    Could grow in 3D space
    Recruitment order competiton
    Vary number of axons allowed at each junction for start
    display activity on axons
    Stress Threshold
    Firing Rate 

results:
    1) Strong size punishment can lead to stable multiple innervation
    2) linear competition destabilizes extremes
    3) linear competition leads to linear arrangement of multiple
    innervation

%}


while 1
    clear all
    
    %% Shape muscle
    jSiz = [ 10 10 ]; %junction size
    jNum = 100; %junction number
    aNum = 10; % axon number
    
    %% Shape Axons
    startSize = (1:aNum).^2+2; %relative size reflect number of junctons at which an axon is present
    startSize = startSize./startSize;
    biggestAx = .8; %precent of axons occupied by biggest axon
    
    extRate = 100; %rate of extension
    retRate = .2; %rate of retraction
    weightExtension = 0; % range of extension rates (1 doubles max extention)
    weightRetraction = 0; % range of retraction rates (1 doubles max retraction)   
    
    occReward = 0; % occupation reduces retraction
    sizPunish = 0; % arbor increases retraction
    delayArbor = 0; % How long does it take arbor size to effect performance
    
    compEffect =  0; % effect of linear competition
    
    %% Shape activity
    
    recruitEffect = 1;
    
    transmitter = ones(1,aNum); % how much transmitter for each axon
    aThresh = 0.5; % threshold for axon firing (0 sends graded, treats instance as burst)
    jThresh = 0.1;  %percent of pixels releasing required to fire fiber
        
    junctionFireReward = 0; %stabilization of all axons by firing (make negative for punishment)
    hitReward = 0; %increase stability if axon and junction fire together
    missPunishment = 0; %decrease stability if axon fires but junction doesnt
    depolReward = 0; %reward to all inputs for junction depolarization
    releaseReward = 0;  %Reward for firing relative to mean junction depolarization
        
    PunishAFire = 0; %axon activity
    PunishJFire = 0; %punish junction fires
    PunishRelease = 0; %axon activity * avaible transmitter
    PunishDepol = 0; % punish depolarization
    RewardFireTogether = 0;
    RewardGradedTogether = 0;
    
    %% Model parameters
    shift = [-1 0; 0 -1; 1 0; 0 1]; %[ -1 -1; -1 1; 1 -1; 1 1] % extension search area
    showEvery = 100; %delay display
    cmap = hsv(aNum+round(aNum/4));
    cmap = flipud(jet(aNum)) ;
    cmap = cmap(1:aNum,:);
    showFire = .1; %increase fireing axon display towards white
    
    %% make axons
    for a = 1:aNum
        eRat(a) = extRate + a * weightExtension * extRate/aNum; %%
        nativeRetract(a) = retRate + a * weightRetraction * retRate/aNum;
    end
    
    comp  = (1:aNum )/aNum; %% Competition scale
    LUcomp(2:length(comp)+1) = comp;
    
    %% Set up display
    jNum = fix(sqrt(jNum))^2;
    colNum = uint8(aNum + 1);
    cmap(2:aNum+1,:) = cmap(1:aNum,:);
    cmap(1,:) = 0;
    colormap(cmap)
    reps = 10000;
    
    %% make fitness matrix (unused)
    fitness = rand(aNum,aNum);
    
    %% make junctions
    juncsForAx = fix(startSize * jNum/max(startSize) * biggestAx);
    jList = 1:jNum;
    juncsHaveAx = zeros(jNum,aNum);
    for a = 1 : aNum
       randJorder = randperm(jNum); 
       useJ = randJorder(1:juncsForAx(a));
       juncsHaveAx(sub2ind(size(juncsHaveAx),useJ,a*ones(1,length(useJ)))) = 1;
    end
    for j = 1:jNum
        axPresent = [0 find(juncsHaveAx(j,:))];
        juncs(:,:,j) = axPresent(fix(rand(jSiz)*length(axPresent))+1);
    end

    buffJuncs = zeros(jSiz(1)+2,jSiz(2)+2,jNum);
    totalArea = length(juncs(:));
    
    aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
    aSiz = aSiz/totalArea;
    
    %% Set up records
    memFire = zeros(1,aNum);
    memArbor = repmat(aSiz,delayArbor+1,1);
    
    %% make display
    showOnes = zeros(sqrt(jNum) * jSiz(1) + sqrt(jNum)+1);
    j = 0;
    for x = 1:sqrt(jNum)
        for y = 1:sqrt(jNum)
            j = j+1;
            subMap = sub2ind(size(juncs),repmat((1:jSiz(1))',1,jSiz(2)),...
                repmat(1:jSiz(2),jSiz(1),1),ones(jSiz)*j); % junction positions
            showInd(1 + (y-1) * jSiz(1): (y * jSiz(1)),...
                1 + (x-1) * jSiz(1): (x * jSiz(1))) = subMap; % place in 2D
            showOnes(1 + (y-1) * (jSiz(1))+y: (y * (jSiz(1))+y),...
                1 + (x-1) *( jSiz(1))+x: (x * (jSiz(1)))+x) = 1; % place with bars
        end
    end
    showJ = showOnes;
    showJ(showOnes>0) = juncs(showInd)+1;
    showF = showJ*0;
    
    %% Prepare analysis
    memConnected = zeros(aNum);
    
    %% Make plaques
    juncInd = 1:size(showInd,1) * size(showInd,2);
    
    plaques = rand(size(showOnes));
    plaques(~showOnes) = .2;
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = plaques>mean(plaques(:));
    imagesc(plaques)
    pl = plaques(showOnes>0);
    
    
    %% iterate elemination
    clear occ
    r = 0;
    while 1
        r = r+1;
        
        %juncs(pl(:)>0)=0; %% Apply plaques
        
        %% Calculate competition
        jComps = LUcomp(juncs+1);
        jCompMean = sum(sum(jComps,1),2)/prod(jSiz);
        jComp = repmat(jCompMean,[jSiz(1) jSiz(2) 1]);
        jCompDif = abs(jComp-jComps);
        jCompEffect = jCompDif * compEffect; %% effect of competition
        
        %% Calculate occupation
        perjuncs = permute(juncs,[3,1,2]);
        linjuncs = reshape(perjuncs,size(juncs,3),size(juncs,1)*size(juncs,2));
        Hocc = hist(linjuncs',0:aNum)';
        occ = Hocc(:,2:end);
        occ = occ/prod(jSiz);  %get junction occupancy
        convergence = sum(occ>0,2);
        meanConvergence(r) = mean(convergence);
        
        
        %% Get Arbor size
        synSiz = hist(juncs(:),1:aNum);  %get arbor sizes
        synSiz = synSiz/totalArea;  %make size proportional
        aSiz = mean((occ>0),1);
        oldSiz = memArbor(1,:);
        memArbor(1,:) = aSiz; % remember size
        memArbor = circshift(memArbor,-1);
        
        %% Fire
       
        aInput = rand(size(aSiz)).^2;
        sizeExcite = aInput ./ aSiz /aNum * recruitEffect;
        aExcite = recruitEffect * sizeExcite + (1-recruitEffect) * aInput;
        if aThresh >0
            aFire = aExcite >= aThresh;
        else
            aFire = aExcite;
        end
        LUaFire(2:length(aFire)+1) = aFire;
        juncsFiring = LUaFire(juncs+1); %pixels that are firing or how fast they are firing
        aRelease = (transmitter ./ aSiz); %how much each axon has to release
        LUaRelease(2:length(aRelease)+1) = aRelease;
        juncsTransmitter = LUaRelease(juncs+1); %map available transmitter onto junctions
        juncsRelease = juncsTransmitter .* juncsFiring; %calculate transmitter release at each pixel
        jSumInput = squeeze(sum(sum(juncsRelease,1),2))/prod(jSiz); % total release at each junction
         
        %%Release Together
        juncsInput = repmat(permute(jSumInput,[3 2 1]),[jSiz(1) jSiz(2) 1]);
        gradedDif = juncsRelease - juncsInput;
        %without = ~juncsRelease .* juncsInput;
        
        %%Fire Together
        jFire = jSumInput>jThresh;
        juncsFire = repmat(permute(jFire,[3 2 1]),[jSiz(1) jSiz(2) 1]);
        hit = juncsFire & juncsRelease;  %pixel and junction fire together
        miss = ~juncsFire & juncsRelease; %pixel fires, junction doesnt
        
        %% Calculate retraction rates
        axRet = nativeRetract + (sizPunish .* oldSiz); % axon specific retraction
        stabilize = occ * occReward; % j x a space
        probRet = repmat(axRet,jNum,1) - stabilize;
        
        
        %% map retraction rates into junc space
        filJuncs = juncs;
        filJuncs(filJuncs<1) = 1;
        grabProbRet = sub2ind(size(probRet),...
            repmat(permute(1:size(probRet),[3 1 2]),[size(juncs,1) size(juncs,2) 1]),...
            filJuncs);
        jRet = probRet(grabProbRet);
        
        %% Apply competition
        jRet = jRet + jCompEffect;
        jRet = jRet - (hit * hitReward);
        jRet = jRet + (miss * missPunishment);
        jRet = jRet - (juncsFire * junctionFireReward);
       % jRet = jRet - (together * releaseReward);
        jRet = jRet - (juncsInput * depolReward);
        
        
        %% Eliminate
        randRet = rand(size(juncs)); %make random matrix
        randRet(:,:,find(convergence == 1)) = 100; %No elimination from singles
        juncs(jRet>randRet) = 0;
        
        %% Run extensions
        
        buffJuncs(2:size(juncs,1)+1,2:size(juncs,2)+1,:)=juncs;
        
        empties = find(juncs==0);
        [eY eX eZ] = ind2sub([jSiz(1) jSiz(2) jNum], empties);
        
        sY = zeros(size(eY,1),size(shift,1));
        sX = sY;
        for s = 1:size(shift,1)
            sY(:,s) = eY+1 + shift(s,1);
            sX(:,s) = eX+1 + shift(s,2);
        end
        sZ = repmat(eZ,1,size(shift,1));
        surInd = sub2ind(size(buffJuncs),sY,sX,sZ);
        surA = buffJuncs(surInd);
        
        LUeRat(2:length(eRat)+1) = eRat;
        randExt = rand(size(buffJuncs));
        juncExt = LUeRat(buffJuncs+1);
        juncExt = juncExt .* randExt;
        surExt = juncExt(surInd);  %get extention rates of surrounding Axons
        
        minExt = repmat(rand(size(surExt,1),1),1,size(surExt,2)); %set minimum to overcome
        surExt(surExt<minExt) = 0;
        [bestExt bestI] = max(surExt,[],2);
        bestNeighbors = surInd(sub2ind(size(surInd),(1:length(bestI))',bestI));
        bestAxons = buffJuncs(bestNeighbors);
        bestAxons(bestExt <= 0) = 0;
        
        juncs(empties) = bestAxons;
        
        %% Display
        firemap = cmap;
        firemap = cmap + (1 - cmap) .* [0 0 0;repmat(aFire',1,3)] * showFire;
        colormap(firemap)
        
        
        subplot(5,2,[1 3 5 7])
        showJ(showOnes>0) = juncs(showInd)+1;
        image(showJ),
        
        for a = 1: aNum
            present = occ(occ(:,a)>0,:);
            connected(a,:) = sum(present>0,1);
        end
        memConnected = memConnected + connected;
        
        memFire = memFire + aFire;
        
        oldF = showF;
        showF(showOnes>0) =juncsFire(showInd);
        showF = showF + oldF;
        
        if mod(r,showEvery) ==1
            
            subplot(10,2,17)
            image(2:aNum+1)
            title('aNum')
            
            subplot(10,2,19)
            %image(uint8(repmat(memFire*256/showEvery,[1 1 3])))
            bar(memFire)
            title('memFire');
            xlim([0 aNum+1])
            memFire = memFire * 0;
            
            %%
            subplot(5,2,[2 4])
            image(uint8(10 * repmat(connected,[1 1 3])))
            title('connected')
            
            subplot(5,2,[ 6 8])
            image(uint8(repmat(showF,[1 1 3])*256/showEvery))
            showF = showJ*0;
            title('showEvery')
            
            %% show total axon areas
            subplot(5,2,10)
            %hist(juncs(:));
            bar(aSiz)
            xlim([0 aNum+1])
            title('aSiz')
            
            %%Check if finished
            if mean(convergence) == 1
                subplot(5,2,[2 4])
                image(uint8(100/mean(memConnected(:)) * repmat(memConnected,[1 1 3])))
                'single innervation achieved'
                pause(3)
                
                pause(3)
                break
            end
            
        end
        pause(.01)
        
    end
    
    
end

