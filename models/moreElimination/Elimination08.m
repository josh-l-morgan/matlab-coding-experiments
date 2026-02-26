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
    jNum = 36; %junction number
    aNum = 10; % axon number
    jThresh = .1;  %percent of pixels releasing required to fire fiber
    
    %% Shape Axons
    extRate = 100; %rate of extension
    retRate = .2; %rate of retraction
    occReward = 0; % occupation reduces retraction
    sizPunish = 0; % arbor increases retraction
    compEffect =  0; % effect of linear competition
    weightExtension = 0; % range of extension rates (1 doubles max extention)
    weightRetraction = 0; % range of retraction rates (1 doubles max retraction)
    delayArbor = 0; % How long does it take arbor size to effect performance
    skewSize = 1; %skew initial sizes
    
    %% Shape activity
    hitReward = .1; %increase stability if axon and junction fire together
    missPunishment = .1; %decrease stability if axon fires but junction doesnt
    junctionFireReward = 0; %stabilization of all axons by firing (make negative for punishment)
    skewFire = 100; %maximum occupation is skewFire times less likely to fire then minimum
    
    %% Model parameters
    shift = [-1 0; 0 -1; 1 0; 0 1]; %[ -1 -1; -1 1; 1 -1; 1 1] % extension search area
    showEvery = 100; %delay display
    cmap = hsv(aNum);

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
    cmap(2:aNum+1,:) = cmap;
    cmap(1,:) = 0;
    colormap(cmap)
    reps = 10000;
    
    %% make fitness matrix (unused)
    fitness = rand(aNum,aNum);    
    
    %% make junctions
    juncs = fix(2.^(rand(jSiz(1),jSiz(2),jNum))*aNum-aNum)+1;
    testNum = 4;
    test = testNum.^((0:.01:1)/30);
    hist(test)
    buffJuncs = zeros(jSiz(1)+2,jSiz(2)+2,jNum);
    totalArea = length(juncs(:));
    
    aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
    aSiz = aSiz/totalArea;
    
    %% Set up records
    memFire = zeros(1,aNum);
    memArbor = repMat(aSiz,delayArbor+1,1);
    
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
        aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
        aSiz = aSiz/totalArea;  %make size proportional
        oldSiz = memArbor(1,:);
        memArbor(1,:) = aSiz; % remember size
        memArbor = circshift(memArbor,-1);
        
        %% Fire
        fire = (skewFire^rand-1)/skewFire;
        aFire = aSiz<fire;
        LUaFire(2:length(aFire)+1) = aFire;
        juncsRelease = LUaFire(juncs+1); %pixes that are releasing
        jSumInput = squeeze(sum(sum(juncsRelease,1),2))/prod(jSiz);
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
            showF(showOnes>0) =juncsFire(showInd)+1;
            showF = showF + oldF;
            
        if mod(r,showEvery) ==0
            
            subplot(10,2,17)
            image(2:aNum+1)
            
            subplot(10,2,19)
            image(uint8(repmat(memFire*256/showEvery,[1 1 3])))
            memFire = memFire * 0;
            
            %% 
            subplot(5,2,[2 4])
            image(uint8(10 * repmat(connected,[1 1 3])))
            
            subplot(5,2,[ 6 8])
            image(uint8(repmat(showF,[1 1 3])*256/showEvery))
            showF = showJ*0;
            
            %% show total axon areas
            subplot(5,2,10)
            hist(juncs(:));
            
            %%Check if finished
            if mean(convergence) == 1
                subplot(5,2,[2 4 6 8])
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

