 ,
clear all
colormap gray(255)

saltRad = 100;

repulse = 0;
bump = .2;
pull = .01;
repDist = saltRad/5;
bumpDist = saltRad * 1;
pullDist = saltRad * 1;
touchDist = saltRad * 2;
snapDist = saltRad * 2;
edgeLoss = .001;

num = 50;
acc = .5;
grav = .001;
vLoss = .99;

fsize = 1000;
Ysize = fsize;
Xsize = fsize;
Zsize = fsize;
imageFreq = 40;
maxEdges = 6;
edgeSlow = 0;
slowEnough = 1;
edges = [];%[1 2; 1 3; 1 4; 2 3 ; 2 4; 3 4];
maxSpeed = 10;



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
    
    temp = ((sin(r/5000+pi/2)+1)/2)^3 * acc;
    
    %% lose edges
    eRand = rand(size(edges,1),1);
    edges = edges(eRand>edgeLoss,:);
    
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
    
    %% snap
    if ~isempty(edges)
        edgeInd = sub2ind([num num],edges(:,1),edges(:,2));
        edgeDist = dist(edgeInd);
        edges = edges(edgeDist<snapDist,:);
    end
    
    %% bump
    %bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    
    bumpForce = bump * (dist<bumpDist);
    yPush = yDif./sumDif.*bumpForce;
    xPush =xDif./sumDif.*bumpForce;
    zPush = zDif./sumDif.*bumpForce;
    
    yPush(isnan(yPush)) = 0;
    xPush(isnan(xPush)) = 0;
    zPush(isnan(zPush)) = 0;
    
    vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
    vec = vec + vecPush;
    
    
    %% touch make edges
    
    histE = hist(edges(:),1:num);
    tooMany = histE < maxEdges;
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
        
        if 0
            scatter3(pos(:,1),pos(:,2),pos(:,3),20*saltRad,'.','k')
            xAng = xAng + .03;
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
            
            pause(.01)
            hold off
            
        else
            
            
            subplot(1,2,1)
            scatter3(pos(:,1),pos(:,2),pos(:,3),20*saltRad,'.','k')
            hold on
            
            
            xAng = xAng + .03;
            %view(xAng,15)
            camY = sin(xAng);
            camX = cos(xAng);
            view([camY camX .2])
            set(gca,'CameraViewAngle',5,'projection','perspective')
            xlim([0 fsize*2]);
            ylim([0 fsize]);
            zlim([0 fsize]);
            
            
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
            
            pause(.01)
            hold off
            
            
            subplot(1,2,2)
            
            scatter3(pos(:,1),pos(:,2),pos(:,3),20*saltRad,'.','k')
            hold on
           
            
            xAng2 = xAng - 2;
            %view(xAng,15)
            camY = sin(xAng);
            camX = cos(xAng);
            view([camY camX .2])
            set(gca,'CameraViewAngle',5,'projection','perspective')
            xlim([0 fsize*2]);
            ylim([0 fsize]);
            zlim([0 fsize]);
            
            
            plot3([pos(edges(:,1),1) pos(edges(:,2),1)]',...
                [pos(edges(:,1),2) pos(edges(:,2),2)]',[pos(edges(:,1),3) pos(edges(:,2),3)]','r');
            
            axis off
            grid off
            set(gcf,'color','w')
            % text(0,0,sprintf('%01.05f',temp));
            
           plot3([corners(borders(:,1),1)  corners(borders(:,2),1)]',...
                [corners(borders(:,1),2) corners(borders(:,2),2)]',...
                [corners(borders(:,1),3) corners(borders(:,2),3)]','color',...
                bluered(ceil(temp*100/acc),:));
            
            pause(.01)
            hold off
            
            
        end
    end
    
    
end


%%
%{

 if 0 %draw 2D raster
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
            ind = sub2ind([Ysize Xsize Zsize],ceil(pos(:,1)),ceil(pos(:,2)),ceil(pos(:,3)));
            uInd = unique(ind);
            histSalt = hist(ind,uInd);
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

%}







