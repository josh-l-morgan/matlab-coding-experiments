
clear all
colormap gray(255)


num = 10;
acc = .1;
grav = .002;
vLoss = .99;
Ysize = 200;
Xsize = 200;
Zsize = 20;
maxEdges = 14;
targDist = 4;
k = 0.1;
edgeSlow = .2;
slowEnough = 0.1
edges = [1 2; 2 3; 3 4; 4 5; 5 6; 7 8];
repulse = 100;
repDist = .5;


wall = repmat([Ysize Xsize Zsize],[num 1]);
salt = zeros(Ysize, Xsize);
reps = 100000000000;
edgeLoss = .00001;
vol = zeros(Ysize,Xsize,Zsize);
pos = rand(num,3) .* repmat([Ysize Xsize Zsize],[num 1]);
vec = rand(num,3)*acc-acc/2 * 0;



for r = 1 : reps
    
    
    if ~isempty(edges)
        
        eRand = rand(size(edges,1),1);
        edges = edges(eRand>edgeLoss,:);
        difPos = pos(edges(:,2),:) - pos(edges(:,1),:);
        distPos = sqrt(sum(difPos.^2,2));
        scaleDif = difPos./repmat(distPos,[1 3]);
        tooClose = distPos<targDist;
        %
        
        
        for e = 1:size(edges,1)
            %difPos = pos(edges(e,2),:) - pos(edges(e,1),:);
            if tooClose(e)
                
                pos(edges(e,1),:) = pos(edges(e,1),:)  - scaleDif(e,:) * targDist/2;
                pos(edges(e,2),:) = pos(edges(e,2),:)  + scaleDif(e,:) * targDist/2;
            else
                vec(edges(e,1),:) = vec(edges(e,1),:) + sign(difPos(e,:)) * k;
                vec(edges(e,2),:) = vec(edges(e,2),:) - sign(difPos(e,:)) * k;
                %         vec(edges(e,1),:) = vec(edges(e,1),:) - tooClose(e) * difPos(e,:) * k * 3;
                %         vec(edges(e,2),:) = vec(edges(e,2),:) + tooClose(e) * difPos(e,:) * k * 3;
                
                
                %         vec(edges(e,1),:) = vec(edges(e,1),:) * edgeSlow;
                %         vec(edges(e,2),:) = vec(edges(e,2),:) * edgeSlow;
            end
            
        end
        
    end
    

    
    yDif = pos(:,1)-pos(:,1)';
    xDif = pos(:,2)-pos(:,2)';
    zDif = pos(:,3)-pos(:,3)';
    sumDif = abs(yDif) + abs(xDif) + abs(zDif);
    dist = sqrt((yDif.^2) + (xDif.^2) + (zDif.^2));
    repForce = repulse * 1./(1+(dist/repDist).^2);
    
    yPush = yDif./sumDif.*repForce;
    xPush =xDif./sumDif.*repForce;
    zPush = zDif./sumDif.*repForce;
    
    yPush(isnan(yPush)) = 0;
    xPush(isnan(xPush)) = 0;
    zPush(isnan(zPush)) = 0;
    
    vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
    vec = vec + vecPush;
    
    %% move
    
    histEdges = hist(edges(:),[1:num]);
    slowAcc = repmat(acc * edgeSlow.^histEdges',[1 3]);
    slowAcc = slowAcc * 0 + acc;
    vec = (vec + rand(num,3) .* slowAcc - slowAcc/2) * vLoss;
    
    vec(:,1) = vec(:,1) - grav;
    pos = pos + vec;
    
    vec(pos<1) = vec(pos<1) * -.5;
    vec(pos>wall) = vec(pos>wall) * -.5;
    pos(pos<1) = 1;
    pos(pos>wall) = wall(pos>wall);
    pos(isnan(pos)) = 1;
    
    %% bump
    saltInd = sub2ind([Ysize Xsize Zsize],ceil(pos(:,1)), ceil(pos(:,2)), ceil(pos(:,3)));
    uInd = unique(saltInd);
    if length(uInd)>1
        histSalt = hist(saltInd,uInd);
    else
        histSalt = length(saltInd);
    end
    hitInd = uInd(histSalt>1);
    
    uEdge = unique(edges(:));
    histEdges = hist(edges(:),uEdge);
    fullEdge = uEdge(histEdges >= maxEdges);
    
    
    for h = 1:length(hitInd)
        [hitY hitX hitZ] = ind2sub([Ysize Xsize Zsize],hitInd(h));
        dists = sqrt((pos(:,1)-hitY).^2 + (pos(:,2)-hitX).^2 + (pos(:,3)-hitZ).^2);
        close = find(dists<2);
        
        if 1
            vec(close,:) = vec(close,:) * -.1;
        end
        
        canCon = setdiff(close,fullEdge);
        if length(canCon)==2
            minVec =  min(sqrt(sum(vec(canCon,:).^2,2)));
            if minVec <= slowEnough
                edges = cat(1,edges,sort(canCon(:))');
                vec(canCon,:) = repmat(mean(vec(canCon,:),1),[length(canCon) 1]);
            end
        end
        
    end
    
    if~isempty(edges) %only unique edges
        eInd = sub2ind([num num],edges(:,1),edges(:,2));
        ueInd = unique(eInd);
        [e1 e2] = ind2sub([num num],ueInd);
        edges = [e1 e2];
    end
    
    
    
    
    %% show
    saltR = 100 - 100 * pos(:,3)/Zsize;
    saltG = 100 - 100 * pos(:,3)/Zsize;
    saltB = 100 - 40 * pos(:,3)/Zsize;
    
    saltRf = zeros(Ysize, Xsize);
    saltGf = zeros(Ysize, Xsize);
    saltBf = zeros(Ysize, Xsize);
    
    saltInd = sub2ind([Ysize Xsize],ceil(pos(:,1)), ceil(pos(:,2)));
    saltRf(saltInd) = saltR;
    saltGf(saltInd) = saltG;
    saltBf(saltInd) = saltB;
    
    vol = vol * 0;
    
    if 0
        [y x z] = ind2sub([Ysize Xsize Zsize], uInd);
        distCol = [255 255 100];
        edgeCol = [100 0 0];
        for c = 1:3
            saltR = 200 - distCol(c) * z/Zsize;
            vol(uInd) = histSalt .* saltR';
            edgeInd = sub2ind([Ysize Xsize Zsize],ceil(pos(edges(:),1)),...
                ceil(pos(edges(:),2)), ceil(pos(edges(:),3)));
            vol(edgeInd) = vol(edgeInd) + edgeCol(c);
            
            saltColSum(:,:,c) = sum(vol,3);
        end
        saltCol = saltColSum*.2;
    else
        
        
        edgeInd = sub2ind([Ysize Xsize],ceil(pos(edges(:),1)), ceil(pos(edges(:),2)));
        saltRf(edgeInd) = saltRf(edgeInd)+100;
        
        saltCol= (uint8(cat(3,saltRf,saltGf,saltBf) * 2 ));
        
        saltCol(ceil(pos(1,1)),ceil(pos(1,2)),:) = [ 0 255 0];
    end
    image(uint8(flipud(saltCol)));
    pause(.01)
    
end










