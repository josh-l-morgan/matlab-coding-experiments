
clear all
colormap gray(255)


num = 1000;
acc = .2;
grav = .005;
vLoss = 0.99;
fsize = 300;
salt = zeros(fsize);
k = 0.1;
reps = 100000000000;
edgeLoss = .00001;
vol = zeros(fsize,fsize,fsize);
pos = rand(num,3)*fsize;
vec = rand(num,3)*acc-acc/2 * 0;


edges = [];

for r = 1 : reps
     
    if ~isempty(edges)
        targDist = 1;
        
    eRand = rand(size(edges,1),1);
    edges = edges(eRand>edgeLoss,:);
    difPos = pos(edges(:,2),:) - pos(edges(:,1),:);
    distPos = sqrt(sum(difPos.^2,2));
    scaleDif = difPos./repmat(distPos,[1 3]);
    tooClose = distPos<targDist;
    %
    
    for e = 1:size(edges,1)
        %difPos = pos(edges(e,2),:) - pos(edges(e,1),:);
        vec(edges(e,1),:) = vec(edges(e,1),:) + difPos(e,:) * k;
        vec(edges(e,2),:) = vec(edges(e,2),:) - difPos(e,:) * k;
%         vec(edges(e,1),:) = vec(edges(e,1),:) - tooClose(e) * difPos(e,:) * k * 3;
%         vec(edges(e,2),:) = vec(edges(e,2),:) + tooClose(e) * difPos(e,:) * k * 3;
        pos(edges(e,1),:) = pos(edges(e,1),:) - tooClose(e) * scaleDif(e,:) * targDist/2;
        pos(edges(e,2),:) = pos(edges(e,2),:) + tooClose(e) * scaleDif(e,:) * targDist/2;
        
    end
    
    end
    
  %% move
    
    vec = (vec + rand(num,3) * acc - acc/2) * vLoss;
    vec(:,1) = vec(:,1) - grav;
    
    pos = pos + vec;
    
    vec(pos<1) = vec(pos<1) * -.5;
    vec(pos>fsize) = vec(pos>fsize) * -.5;
    pos(pos<1) = 1;
    pos(pos>fsize) = fsize;
    
   
    %% bump
   saltInd = sub2ind([fsize fsize fsize],ceil(pos(:,1)), ceil(pos(:,2)), ceil(pos(:,3)));
   uInd = unique(saltInd);
   if length(uInd)>1
       histSalt = hist(saltInd,uInd);
   else
       histSalt = length(saltInd);
   end
   hitInd = uInd(histSalt>1);
   
   maxEdges = 4;
   uEdge = unique(edges(:));
   histEdges = hist(edges(:),uEdge);
   fullEdge = uEdge(histEdges >= maxEdges);
   
   
   for h = 1:length(hitInd)
        [hitY hitX hitZ] = ind2sub([fsize fsize fsize],hitInd(h));
        dists = sqrt((pos(:,1)-hitY).^2 + (pos(:,2)-hitX).^2 + (pos(:,3)-hitZ).^2);
        close = find(dists<2);
        
        if 1
            vec(close,:) = vec(close,:) * -0.5;
        end
        
        canCon = setdiff(close,fullEdge);
        if length(canCon)==2
            edges = cat(1,edges,sort(canCon(:))');
            vec(canCon,:) = repmat(mean(vec(canCon,:),1),[length(canCon) 1]);
            
        end
        
   end
   
   if~isempty(edges) %only unique edges
       eInd = sub2ind([num num],edges(:,1),edges(:,2));
       ueInd = unique(eInd);
       [e1 e2] = ind2sub([num num],ueInd);
       edges = [e1 e2];
   end
    
   
         
    
    %% show
    saltR = 100 - 100 * pos(:,3)/fsize;
    saltG = 100 - 100 * pos(:,3)/fsize;
    saltB = 100 - 40 * pos(:,3)/fsize;
    
    saltRf = zeros(fsize);
    saltGf = zeros(fsize);
    saltBf = zeros(fsize);
    
    saltInd = sub2ind([fsize fsize],ceil(pos(:,1)), ceil(pos(:,2)));
    saltRf(saltInd) = saltR;
    saltGf(saltInd) = saltG;
    saltBf(saltInd) = saltB;
    
    vol = vol * 0;
    
    if 0
        [y x z] = ind2sub([fsize fsize fsize], uInd);
        distCol = [255 255 100];
        edgeCol = [100 0 0];
        for c = 1:3
            saltR = 200 - distCol(c) * z/fsize;
            vol(uInd) = histSalt .* saltR';
            edgeInd = sub2ind([fsize fsize fsize],ceil(pos(edges(:),1)),...
                ceil(pos(edges(:),2)), ceil(pos(edges(:),3)));
            vol(edgeInd) = vol(edgeInd) + edgeCol(c);
            
            saltColSum(:,:,c) = sum(vol,3);
        end
        saltCol = saltColSum*.2;
    else
        
        
        edgeInd = sub2ind([fsize fsize],ceil(pos(edges(:),1)), ceil(pos(edges(:),2)));
        saltRf(edgeInd) = saltRf(edgeInd)+100;
        
        saltCol= (uint8(cat(3,saltRf,saltGf,saltBf) * 2 ));
    end
    image(uint8(flipud(saltCol)));
    size(edges,1)
    pause(.01)
    
end










