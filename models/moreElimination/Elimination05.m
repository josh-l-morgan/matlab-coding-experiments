
%% add time lag for feedback
%% pair matching fitness.


while 1
    clear all
    
    jSiz = [ 30 30 ]; %junction size
    jNum = 36; %junction number
    jNum = fix(sqrt(jNum))^2;
    aNum = 10; % axon number
    colNum = uint8(aNum + 1);
    cmap = hsv(aNum);
    cmap(2:aNum+1,:) = cmap;
    cmap(1,:) = .2;
    colormap(cmap)
    
    extRate = 4; %rate of extension
    retRate = .3; %rate of retraction
    resource = 10;
    occReward = 0.01; %reward for junction occupation
    sizPunish = .9; %punishment for arbor size
    compEffect = .1;
    
    reps = 10000;
    showEvery = 1; %delay display
    
    %% make fitness matrix
    fitness = rand(aNum,aNum);
    
    
    %% make junctions
    juncs = fix(rand(jSiz(1),jSiz(2),jNum)*aNum)+1;
    buffJuncs = zeros(jSiz(1)+2,jSiz(2)+2,jNum);
    totalArea = length(juncs(:));
    
    %% make axons
    for a = 1:aNum
        eRat(a) = extRate ; %%
        nativeRetract(a) = retRate;
    end
    
    comp  = ((1:aNum)/aNum - .5)*2;
    LUcomp(2:length(comp)+1) = comp;
    
    %% make display
    showOnes = zeros(sqrt(jNum) * jSiz(1) + sqrt(jNum)+1);
    j = 0;
    for x = 1:sqrt(jNum)
        for y = 1:sqrt(jNum)
            j = j+1;
            subMap = sub2ind(size(juncs),repmat((1:jSiz(1))',1,jSiz(2)),...
                repmat(1:jSiz(2),jSiz(1),1),ones(jSiz)*j);
            
            showInd(1 + (y-1) * jSiz(1): (y * jSiz(1)),...
                1 + (x-1) * jSiz(1): (x * jSiz(1))) = subMap;
            
            showOnes(1 + (y-1) * (jSiz(1))+y: (y * (jSiz(1))+y),...
                1 + (x-1) *( jSiz(1))+x: (x * (jSiz(1)))+x) = 1;
            
        end
    end
    showJ = showOnes;
    
    showJ(showOnes>0) = juncs(showInd)+1;
    juncInd = 1:size(showInd,1) * size(showInd,2);
    
    plaques = rand(size(showOnes));
    plaques(~showOnes) = .2;
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = plaques>mean(plaques(:));
    imagesc(plaques)
    pl = plaques(showOnes>0);
    
    
    image(showJ)
    
    %% iterate elemination
    clear occ
    r = 0;
    while 1
        r = r+1;
        
        %juncs(pl(:)>0)=0;
        
        %% Calculate competition
        jComps = LUcomp(juncs+1);
        jCompMean = sum(sum(jComps,1),2)/prod(jSiz);
        jComp = repmat(jCompMean,[jSiz(1) jSiz(2) 1]);
        jCompDif = abs(jComp-jComps);
        jCompEffect = jCompDif * compEffect;
        
        
        perjuncs = permute(juncs,[3,1,2]);
        linjuncs = reshape(perjuncs,size(juncs,3),size(juncs,1)*size(juncs,2));
        
        occ = hist(linjuncs',1:aNum)';
        
        occ = occ/prod(jSiz);  %get junction occupancy
        aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
        aSiz = aSiz/totalArea;  %make size proportional
        
        axRet = nativeRetract + (sizPunish .* aSiz); % axon specific retraction
        stabilize = occ * occReward;
        
        probRet = repmat(axRet,jNum,1) - stabilize;
        
        filJuncs = juncs;
        filJuncs(filJuncs<1) = 1;
        grabProbRet = sub2ind(size(probRet),...
            repmat(permute(1:size(probRet),[3 1 2]),[size(juncs,1) size(juncs,2) 1]),...
            filJuncs);
        
        
%         LUaxRet(2:length(axRet)+1) = axRet;
%         juncRet = LUaxRet(juncs+1);
%         
        randRet = rand(size(juncs)); %make random matrix
        
        jRet = probRet(grabProbRet);
        jRet = jRet + jCompEffect;
        juncs(jRet>randRet) = 0;
        
        
        %% Run extensions
        
        buffJuncs(2:size(juncs,1)+1,2:size(juncs,2)+1,:)=juncs;
        
        empties = find(juncs==0);
        [eY eX eZ] = ind2sub([jSiz(1) jSiz(2) jNum], empties);
        
        shift = [-1 0; 0 -1; 1 0; 0 1];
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
        %bestI(bestExt == 0) = 0;
        bestNeighbors = surInd(sub2ind(size(surInd),(1:length(bestI))',bestI));
        bestAxons = buffJuncs(bestNeighbors);
        bestAxons(bestExt <= 0) = 0;
        
        juncs(empties) = bestAxons;
        
        
        
        %% Display
        
        
        
        
        if mod(r,showEvery) ==0
            
            showJ(showOnes>0) = juncs(showInd)+1;
            image(showJ),pause(.01)
            %if sum(sum(occ>0,2)==1)== size(occ,1)
             if mean(sum(occ>0,2))<=1   
                'single innervation achieved'
                pause(3)
                break
            end
        end
    end
    
    
end

