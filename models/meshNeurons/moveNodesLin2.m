function[s] = moveNodesLin2(s,f,e,pDif,sumDif,dist);

num = size(s.pos,1);

if ~exist('pDif','var')
    pDif = dimDif(s.pos);
    sumDif = sum(abs(pDif),3);
    dist = sqrt(sum(pDif.^2,3));

end




%% Edge attract 0.001
if f.pull
    % pullForce = f.pull * (dist/pullDist);
    %pullForce = f.pull * (dist/pullDist);%*0+1);;%(1+(dist/pullDist));
    
    force = f.pull * (dist>f.pullDist);
    force = force .* (s.con+s.con');
    
    pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]);
    pPush(isnan(pPush)) = 0;
    vecPush = squeeze(sum(pPush,2));
    
    s.vec = s.vec - vecPush;
end

%% salts bump each other 0.001
if f.bump
    %bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    force = f.bump * (dist<f.bumpDist);
    pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]);
    pPush(isnan(pPush)) = 0;
    vecPush = squeeze(sum(pPush,2));
    s.vec = s.vec + vecPush;
end

%% Repulse all push against all
if f.repulse
    force = repulse * 1./(1+(dist/repDist).^4);
    pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]);
    pPush(isnan(pPush)) = 0;
    vecPush = squeeze(sum(pPush,2));
    s.vec = s.vec + vecPush;
end

%% Attract all push against all
if f.attract
    force = attract * 1./(1+(dist/attDist).^2);
    pPush = pDif ./ repmat(sumDif,[1 1 3]) .* repmat(force,[1 1 3]);
    pPush(isnan(pPush)) = 0;
    vecPush = squeeze(sum(pPush,2));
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
s.pos = s.pos + s.vec;


%% Wall 0.00002

s.vec(s.pos<1) = s.vec(s.pos<1) * -1 * e.wallBounce;
s.vec(s.pos>s.wall) = s.vec(s.pos>s.wall) * -1 * e.wallBounce;
s.pos(s.pos<1) = 1;
s.pos(s.pos>s.wall) = s.wall(s.pos>s.wall);
s.pos(isnan(s.pos)) = 1;












