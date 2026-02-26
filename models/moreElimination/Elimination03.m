
%% add time lag for feedback
%% pair matching fitness.




while 1
    clear all
    
    jSiz = [ 5 5 ]; %junction size
    jNum = 36; %junction number
    jNum = fix(sqrt(jNum))^2;
    aNum = 5; % axon number
    colNum = uint8(aNum + 1);
    cmap = lines(100);
    cmap(1,:) = 0;
    colormap(cmap)
    
    extRate = .1; %rate of extension
    retRate = .1; %rate of retraction
    resource = 10;
    occReward = .0001; %reward for junction occupation
    sizPunish = .9; %punishment for arbor size
    
    reps = 1000;
    showEvery = 10; %delay display
    
    %% make fitness matrix
    fitness = rand(aNum,aNum);
    
    
    %% make junctions
    juncs = fix(rand(jSiz(1),jSiz(2),jNum)*aNum)+1;
    buffJuncs = zeros(jSiz(1)+2,jSiz(2)+2,jNum);
    totalArea = length(juncs(:));
    
    %% make axons
    for a = 1:aNum
        eRat(a) = extRate; %%
        nativeRetract(a) = retRate;
    end
    
    %% iterate elemination
    clear occ
    for r = 1: reps
        
        for a = 1:aNum %check occupancy of each axon
            occ(:,a) = squeeze(sum(sum(juncs==a,1),2));
        end
        
        occ = occ/prod(jSiz);  %get junction occupancy
        aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
        aSiz = aSiz/totalArea;  %make size proportional
        
        axRet = nativeRetract + (sizPunish .* aSiz); % axon specific retraction
        stabilize = occ * occReward;
        probRet = repmat(axRet,jNum,1) - stabilize;
        
        LUaxRet(2:length(axRet)+1) = axRet;
        juncRet = LUaxRet(juncs+1);
        
        randRet = rand(size(juncs));
        juncs(juncRet>randRet) = 0;
        
        
        if mod(r,showEvery) ==0
            subNum = fix(sqrt(jNum));
            for j = 1: jNum
                subplot(subNum,subNum,j)
                image(juncs(:,:,j)+1)
            end
            pause(.1)
        end
        
        
        %% Run extensions
        empties = find(~juncs);
        [eY eX eZ] = ind2sub([jSiz(1) jSiz(2) jNum], empties);
        eYX = [eY eX];
        shift = [-1 0; 0 -1; 1 0; 0 1];
        
        buffJuncs(2:size(juncs,1)+1,2:size(juncs,2)+1,:)=juncs;
        for e = 1:length(empties)
            sur(:,1) = shift(:,1) + eY(e)+1;
            sur(:,2) = shift(:,2) + eX(e)+1;
            sur(:,3) = eZ(e);
            targA = sub2ind([jSiz(1)+2 jSiz(2)+2 jNum],sur(:,1),sur(:,2),sur(:,3));
            surA = buffJuncs(targA);
            surA = surA(surA>0);
            %nearby = find(surA);
            
            if length(surA) == 1 %if there is a nearby axon
                juncs(eY(e),eX(e),eZ(e)) = surA;
            elseif length(surA)>1
                drive = eRat(surA);
                sumD = 0;
                pickD = rand * sum(drive);
                for a = 1:length(drive)
                    sumD = sumD + drive(a);
                    if sumD>=pickD, win = surA(a); break,end
                end
                
                juncs(eY(e),eX(e),eZ(e)) = win;
            end
            
            
        end
        
        
        %% Display
        if mod(r,showEvery) ==0
            subNum = fix(sqrt(jNum));
            for j = 1: jNum
                subplot(subNum,subNum,j)
                image(juncs(:,:,j)+1)
            end
            pause(.1)
            
            r
        end
    end
    
    
end

