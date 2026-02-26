function[s] = moveNodesLin1(s,f,e)
%,pDif,sumDif,dist);
dist = [];
num = size(s.pos,1);
% 
% if ~exist('pDif','var')
%     pDif = dimDif(s.pos);
%     sumDif = sum(abs(pDif),3);
%     dist = sqrt(sum(pDif.^2,3));
% end

forceMat = zeros(s.num,s.num);
flip2 = [2 1];

%% temp prox




%% Edge attract 0.001

if f.pull
    if 0
        s.bicon = numEdge2BiCon(s.num,s.edges);
        force = f.pull * (dist>f.pullDist);
        force = force .* (s.bicon); %force between connected
        
        pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]); %ammount of force multiplied times fraction of dimensions
        pPush(isnan(pPush)) = 0;
        vecPush = squeeze(sum(pPush,2));
        a = vecPush;
        s.vec = s.vec - vecPush;
    else
        
      
        
        eDif = s.pos(s.edges(:,1),:)-s.pos(s.edges(:,2),:);
        eSumDif = sum(abs(eDif),2);
        eDists = sqrt(sum(eDif.^2,2));
        
        force = f.pull * (eDists>f.pullDist);
        pPush = eDif ./ repmat(eSumDif,[1 3]) .* repmat(force,[1 3]);
        pPush(isnan(pPush)) = 0;
        
        edgeInd = sub2ind([s.num s.num],s.edges(:,1),s.edges(:,2));
        vecPush = zeros(s.num, 3);
        for d = 1:3
            forceMat = forceMat * 0;
            forceMat(edgeInd) = pPush(:,d);
            vecPush(:,d) = (sum(forceMat,2) - sum(forceMat,1)');
        end
        b = vecPush;
%        c = sum(abs(round(a*100) - round(b*100)))
        s.vec = s.vec - vecPush;
    end
    
end

%% salts bump each other 0.001
if f.bump
    if 0
        
        force = f.bump * ((dist<f.bumpDist) & (dist>0));
        pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]);
        pPush(isnan(pPush)) = 0;
        vecPush = squeeze(sum(pPush,2));
        a = vecPush;
        s.vec = s.vec + vecPush;
        
    else
        
        prDif = s.pos(s.prox(:,1),:)-s.pos(s.prox(:,2),:);
        prSumDif = sum(abs(prDif),2);
        prDists = sqrt(sum(prDif.^2,2));
        
        force = f.bump * (prDists < f.bumpDist);
        pPush = prDif ./ repmat(prSumDif,[1 3]) .* repmat(force,[1 3]);
        pPush(isnan(pPush)) = 0;
        
        edgeInd = sub2ind([s.num s.num],s.prox(:,1),s.prox(:,2));
        vecPush = zeros(s.num, 3);
        for d = 1:3
            forceMat = forceMat * 0;
            forceMat(edgeInd) = pPush(:,d);
            vecPush(:,d) = (sum(forceMat,2) - sum(forceMat,1)')/2;
        end
        b = vecPush;
%        c = sum(abs(a - b));
        s.vec = s.vec + vecPush;
    end
end
%% Repulse all push against all
if f.repulse
    repForce = repulse * 1./(1+(dist/repDist).^4);
    vecPush = forceDifVec(repForce,pDif,sumDif);
    s.vec = s.vec + vecPush;
end

%% Attract all push against all
if f.attract
    attForce = f.attract * 1./(1+(dist/f.attDist).^2);
    %attForce = dist * 0 + 1  * f.attract;
    attForce = attForce .* s.canAttract;
    vecPull = forceDifVec(attForce,pDif,sumDif);
    s.vec = s.vec - vecPull;
end

%% Node Wall

if f.nodeWallDist
    %bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    force = f.bump * (dist<f.nodeWallDist);
    vecPush = forceDifVec(bumpForce*10,pDif,sumDif);
    s.vec = s.vec + vecPush;
end
%% Edge Wall

if f.edgeWallDist
    
    
    
    force = f.pull * (eDists>f.edgeWallDist) * 10;
     pPush = eDif ./ repmat(eSumDif,[1 3]) .* repmat(force,[1 3]);
        pPush(isnan(pPush)) = 0;
        
        edgeInd = sub2ind([s.num s.num],s.edges(:,1),s.edges(:,2));
        vecPush = zeros(s.num, 3);
        for d = 1:3
            forceMat = forceMat * 0;
            forceMat(edgeInd) = pPush(:,d);
            vecPush(:,d) = (sum(forceMat,2) - sum(forceMat,1)');
        end
        b = vecPush;
%        c = sum(abs(round(a*100) - round(b*100)))
        s.vec = s.vec - vecPush;
    
end


%% move 0.0004

%%add Heat
s.vec = (s.vec + rand(num,3) * s.temp - s.temp/2) * e.vKeep;
%%add Gravity
s.vec(:,3) = s.vec(:,3) - e.grav;
%%speed limit
speed = sqrt(s.vec(:,1).^2 + s.vec(:,2).^2 + s.vec(:,3).^2);
tooFast = speed>e.maxSpeed;
s.vec(tooFast,:) = s.vec(tooFast,:).* repmat(e.maxSpeed./speed(tooFast),[1 3]);

%%Move
canMoveVec = repmat(s.canMove,[1 3]);
s.pos = s.pos + s.vec .* canMoveVec;



%% Environment Wall 0.00002

tooLow = (s.pos<1) & canMoveVec;
tooHigh = (s.pos>s.wall) & canMoveVec;
s.vec(tooLow) = s.vec(tooLow) * -1 * e.wallBounce;
s.vec(tooHigh) = s.vec(tooHigh) * -1 * e.wallBounce;
s.pos(tooLow) = 1;
s.pos(tooHigh) = s.wall(tooHigh);
s.pos(isnan(s.pos)) = 1;









