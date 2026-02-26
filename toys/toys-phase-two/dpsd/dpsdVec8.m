
clear all
colormap gray(255)


%% define particles
saltRad = 100;
repulse = 0;
bump = .2;
pull = .01;
repDist = saltRad/5;
bumpDist = saltRad * 1;
pullDist = saltRad * 1;
touchDist = saltRad * 2;
snapDist = saltRad * 2;
edgeLoss = 0;
maxEdges = 100;

slowEnough = 1;
edgeSlow = 0;

num = 100;
acc = 1;
grav = .001;
vLoss = .99;

fsize = 1000;
imageFreq = 5;
spinStep =  .02;
tempCycle = 1000;
maxSpeed = 100;

edges = [];%[1 2; 1 3; 1 4; 2 3 ; 2 4; 3 4];

%% set up constants
Ysize = fsize;
Xsize = fsize;
Zsize = fsize;
wall = repmat([Ysize Xsize Zsize],[num 1]);
salt = zeros(Ysize, Xsize);
reps = 100000000000;
%%vol = zeros(Ysize,Xsize,Zsize);
pos = rand(num,3) .* repmat([Ysize Xsize Zsize],[num 1]);
vec = rand(num,3)*acc-acc/2 * 0;
xAng = 0;
temp = acc;
corners = [0 0 0; Ysize 0 0; Ysize Xsize 0; 0 Xsize 0];
borders = [1 2; 1 4; 2 3; 3 4];
colSteps = [0:1/100:1]';
bluered = [colSteps colSteps * 0 flipud(colSteps)  ] * .9;

for r = 1 : reps
    
    temp = ((sin(r/tempCycle+pi/2)+1)/2)^3 * acc;
     
    histE = hist(edges(:),1:num);
        tooMany = histE < (maxEdges);
        edgeNum = histE(edges) - maxEdges;
        edgeNum(edgeNum<0) = 0;
        dangerEdge = sum(edgeNum,2);
        
    %% Elimination
    if ~isempty(edges)
       
        edgeLength = sqrt((pos(edges(:,1),1)-pos(edges(:,2),1)).^2 + (pos(edges(:,1),2)-pos(edges(:,2),2)).^2 ...
            + (pos(edges(:,1),3)-pos(edges(:,2),3)).^2);
        dangerLength = (edgeLength-pullDist) / (snapDist - pullDist);
        dangerLength(dangerLength<0) = 0;
        
        
        
        risk = (dangerEdge .* dangerLength).^2 > rand(size(dangerEdge));
        %edges = edges(~risk,:);
        
        %% lose edges
        eRand = rand(size(edges,1),1);
        edges = edges(eRand>edgeLoss,:);
        
        %% snap
        if ~isempty(edges)
            edgeInd = sub2ind([num num],edges(:,1),edges(:,2));
            edgeDist = dist(edgeInd);
            edges = edges(edgeDist<snapDist,:);
        end
    end
    
    %% Make con
    if ~isempty(edges)
        edgeInd = sub2ind([num num], edges(:,1),edges(:,2));
    else
        edgeInd = [];
    end
    con = zeros(num,num);
    con(edgeInd) = 1;
    
    
    %% dist
    
    if 0
        yDif = pos(:,1)-pos(:,1)';
        xDif = pos(:,2)-pos(:,2)';
        zDif = pos(:,3)-pos(:,3)';
    else
        posP1 = permute(pos,[1 3 2]);
        posP2 = permute(pos,[3 1 2]);
        pos1 = repmat(posP1,[1 num 1]);
        pos2 = repmat(posP2,[num 1 1]);
        dif = pos1 - pos2;
        yDif = dif(:,:,1); xDif = dif(:,:,2); zDif = dif(:,:,3);
    end
    sumDif = abs(yDif) + abs(xDif) + abs(zDif);
    
    dist = sqrt((yDif.^2) + (xDif.^2) + (zDif.^2));
    
    
    
    %% bump
    %bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    
    bumpForce = bump * (dist<bumpDist);
    yPush = yDif ./ sumDif .* bumpForce;
    xPush =xDif ./ sumDif .* bumpForce;
    zPush = zDif ./ sumDif .*  bumpForce;
    
    yPush(isnan(yPush)) = 0;
    xPush(isnan(xPush)) = 0;
    zPush(isnan(zPush)) = 0;
    
    vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
    vec = vec + vecPush;
    
    
    %% touch make edges
    
    histE
    tooManyMat = repmat(tooMany,[num 1]) & repmat(tooMany',[1 num]);
    touchCon = (dist>0) & (dist<=touchDist) & tooManyMat;
    [y x] = find(touchCon>0);
    
    newEdges = [y x];
    edges = cat(1,edges,newEdges);
    
    
    if ~isempty(edges)
        
        edges = sort(edges,2);
        eInd = sub2ind([num num],edges(:,1),edges(:,2));
        ueInd = unique(eInd);
        [e1 e2] = ind2sub([num num],ueInd);
        edges = [e1 e2];
    end
    
    %% repulse
    if repulse
        repForce = repulse * 1./(1+(dist/repDist).^4);
        
        yPush = yDif./sumDif.*repForce;
        xPush =xDif./sumDif.*repForce;
        zPush = zDif./sumDif.*repForce;
        
        yPush(isnan(yPush)) = 0;
        xPush(isnan(xPush)) = 0;
        zPush(isnan(zPush)) = 0;
        
        vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
        vec = vec + vecPush;
    end
    
    %% attract
    
    % pullForce = pull * (dist/pullDist);
    %pullForce = pull * (dist/pullDist);%*0+1);;%(1+(dist/pullDist));
    pullForce = pull * (dist>pullDist);
    pullForce = pullForce .* (con+con');
    
    yPull = yDif./sumDif.*pullForce;
    xPull =xDif./sumDif.*pullForce;
    zPull = zDif./sumDif.*pullForce;
    
    yPull(isnan(yPull)) = 0;
    xPull(isnan(xPull)) = 0;
    zPull(isnan(zPull)) = 0;
    
    vecPull = [sum(yPull,2) sum(xPull,2) sum(zPull,2)];
    vec = vec - vecPull;
    
    %% move
    
    histEdges = hist(edges(:),[1:num]);
    slowAcc = repmat(acc * edgeSlow.^histEdges',[1 3]);
    slowAcc = slowAcc *  temp;
    slowAcc = slowAcc * 0 + temp;
    vec = (vec + rand(num,3) .* slowAcc - slowAcc/2) * vLoss;
    
    vec(:,3) = vec(:,3) - grav;
    
    speed = sqrt(vec(:,1).^2 + vec(:,2).^2 + vec(:,3).^2);
    tooFast = speed>maxSpeed;
    vec(tooFast,:) = vec(tooFast,:).* repmat(maxSpeed./speed(tooFast),[1 3]);
    pos = pos + vec;
    
    vec(pos<1) = vec(pos<1) * -.99;
    vec(pos>wall) = vec(pos>wall) * -.99;
    pos(pos<1) = 1;
    pos(pos>wall) = wall(pos>wall);
    pos(isnan(pos)) = 1;
    
    
    %% show
    if ~(mod(r,imageFreq))
        clf
        
        scatter3(pos(:,1),pos(:,2),pos(:,3),10*saltRad,'.','k')
        xAng = xAng + spinStep;
        %view(xAng,15)
        camY = sin(xAng);
        camX = cos(xAng);
        view([camY camX .2])
        set(gca,'CameraViewAngle',7,'projection','perspective')
        xlim([0 fsize]);
        ylim([0 fsize]);
        zlim([0 fsize]);
        hold on
        
        
        plot3([pos(edges(:,1),1) pos(edges(:,2),1)]',...
            [pos(edges(:,1),2) pos(edges(:,2),2)]',[pos(edges(:,1),3) pos(edges(:,2),3)]','r');
        
        axis off
        grid off
        set(gcf,'color','w')
        % text(0,0,sprintf('%01.05f',temp));
        
        
        
        plot3([corners(borders(:,1),1) corners(borders(:,2),1)]',...
            [corners(borders(:,1),2) corners(borders(:,2),2)]',...
            [corners(borders(:,1),3) corners(borders(:,2),3)]','color',...
            bluered(ceil(temp*100/acc),:));
        
        pause(.0001)
        hold off
        
        
    end
    
    
end

