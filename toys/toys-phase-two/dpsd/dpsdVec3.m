
clear all
colormap gray(255)

repulse = .01;
repDist = 1;
bump = .1;
bumpDist = .1;
pull = .01;
pullDist = 100;
touchDist = 1;

num = 200;
acc = .05;
grav = .0001;
vLoss = .99;
Ysize = 200;
Xsize = 200;
Zsize = 200;
maxEdges = 4;
edgeSlow = 1;
slowEnough = 1;
edges = [1 2; 2 3; 3 4 ; 4 5 ; 5 6];
maxSpeed = 10;



wall = repmat([Ysize Xsize Zsize],[num 1]);
salt = zeros(Ysize, Xsize);
reps = 100000000000;
edgeLoss = .00001;
vol = zeros(Ysize,Xsize,Zsize);
pos = rand(num,3) .* repmat([Ysize Xsize Zsize],[num 1]);
vec = rand(num,3)*acc-acc/2 * 0;
xAng = 0;


for r = 1 : reps
    
    
    
    %% lose edges
    eRand = rand(size(edges,1),1);
    edges = edges(eRand>edgeLoss,:);
    
    %% Make con
    edgeInd = sub2ind([num num], edges(:,1),edges(:,2));
    con = zeros(num,num);
    con(edgeInd) = 1;
    
    
    %% dist
    yDif = pos(:,1)-pos(:,1)';
    xDif = pos(:,2)-pos(:,2)';
    zDif = pos(:,3)-pos(:,3)';
    sumDif = abs(yDif) + abs(xDif) + abs(zDif);
    dist = sqrt((yDif.^2) + (xDif.^2) + (zDif.^2));
    
    %% bump
    bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    
    yPush = yDif./sumDif.*bumpForce;
    xPush =xDif./sumDif.*bumpForce;
    zPush = zDif./sumDif.*bumpForce;
    
    yPush(isnan(yPush)) = 0;
    xPush(isnan(xPush)) = 0;
    zPush(isnan(zPush)) = 0;
    
    vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
    vec = vec + vecPush;
    
    
    %% touch
    touchCon = (dist>0) & (dist<=touchDist);
    [y x] = find(touchCon);
    newEdges = [y x];
    edges = cat(1,edges,newEdges);
    
    %% only unique edges
    
    if~isempty(edges)
        eInd = sub2ind([num num],edges(:,1),edges(:,2));
        ueInd = unique(eInd);
        [e1 e2] = ind2sub([num num],ueInd);
        edges = [e1 e2];
    end
    
    %% repulse
    repForce = repulse * 1./(1+(dist/repDist).^2);
    
    yPush = yDif./sumDif.*repForce;
    xPush =xDif./sumDif.*repForce;
    zPush = zDif./sumDif.*repForce;
    
    yPush(isnan(yPush)) = 0;
    xPush(isnan(xPush)) = 0;
    zPush(isnan(zPush)) = 0;
    
    vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
    vec = vec + vecPush;
    
    
    %% attract
    
    pullForce = pull * (dist/pullDist);
    %pullForce = pull * (dist/pullDist);%*0+1);;%(1+(dist/pullDist));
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
    slowAcc = slowAcc *  acc;
    slowAcc = slowAcc * 0 + acc;
    vec = (vec + rand(num,3) .* slowAcc - slowAcc/2) * vLoss;
    
    vec(:,1) = vec(:,1) - grav;
    vec(abs(vec)>maxSpeed) = sign(vec(abs(vec)>maxSpeed)) * maxSpeed;
    pos = pos + vec;
    
    vec(pos<1) = vec(pos<1) * -.99;
    vec(pos>wall) = vec(pos>wall) * -.99;
    pos(pos<1) = 1;
    pos(pos>wall) = wall(pos>wall);
    pos(isnan(pos)) = 1;
    
    
    %% show
    if ~(mod(r,10))
        saltR = 50 - 50 * pos(:,3)/Zsize;
        saltG = 50 - 50 * pos(:,3)/Zsize;
        saltB = 50 - 20 * pos(:,3)/Zsize;
        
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
        
        if 1
            image(uint8(flipud(saltCol)));
        else
            scatter3(pos(:,1),pos(:,2),pos(:,3),'.','k')
            xAng = xAng + .4;
            view(xAng,45)
            xlim([0 Xsize]);
            ylim([0 Ysize]);
            zlim([0 Zsize]);
        end
        pause(.01)
    end
    
    
end










