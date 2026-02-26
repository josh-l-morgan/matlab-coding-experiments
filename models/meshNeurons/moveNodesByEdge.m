function[s] = moveNodesByEdge(s,f,e,pDif,sumDif,dist);

num = size(s.pos,1);

if ~exist('pDif','var')    
    pDif = dimDif(s.pos);
    sumDif = sum(abs(pDif),3);
    dist = sqrt(sum(pDif.^2,3));
end



%% Edge attract 0.001

tic
if f.pull
    %pullForce = f.pull * (dist/f.pullDist);
    %pullForce = f.pull * (dist/pullDist);%*0+1);;%(1+(dist/pullDist));
    
     pullForce = f.pull * (dist>f.pullDist);
    pullForce = pullForce .* (s.con+s.con');
    vecPull = forceDifVec(pullForce,pDif,sumDif);
    s.vec = s.vec - vecPull;
end
toc




%% salts bump each other 0.001
if f.bump
    %bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    bumpForce = f.bump * (dist<f.bumpDist);
    vecPush = forceDifVec(bumpForce,pDif,sumDif);
    s.vec = s.vec + vecPush;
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
    %pullForce = f.pull * (dist/f.edgeWallDist).^4;

    pullForce = f.pull * (dist>f.edgeWallDist)*10;
    pullForce = pullForce .* (s.con+s.con');
    vecPull = forceDifVec(pullForce ,pDif,sumDif);
    s.vec = s.vec - vecPull;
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









