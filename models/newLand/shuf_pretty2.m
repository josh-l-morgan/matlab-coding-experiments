function[] = shuffleFields()

fSize = 256; %128 = fast, 256 = standard
reps = 10000000;
showStep = 1;
cv = 1; %chunk value
scaleRock = 100;
scaleSand = 20;

pRain.on = 1;
pRain.cycleTime = 100;
pRain.cycleSin = .9;
pRain.density = .001;
pRain.dropSize = 3;
pRain.evaporate = .001;
pRain.table = 1; %0 to inactivate, 1 to reduce water level when it exceded median

siltSettleFrac = 0.001;

%%Make field parameters
pDefault.cv = 1;
pDefault.maxSlp = 0;
pDefault.addNoise = 0;
pDefault.addNoiseExp = 1;
pDefault.fSize = fSize;
pDefault.valMin = 0;
pDefault.valRange = 0;
pDefault.alphMin = 0.01;
pDefault.maxAlpha = 1;
pDefault.minAlpha = 0;
pDefault.alphMax = 1;
pDefault.moveFrac = .5;
pDefault.d = ones(fSize) * pDefault.maxSlp;


pRock = pDefault;
pRock.valRange = 0;
pRock.maxSlp = 2;
pRock.cv = .5;

pSand = pDefault;
pSand.valRange = 0;
pSand.alphMin = 0;
pSand.minAlpha = 1;
pSand.alphMax = 1;
pSand.maxAlph = 1;
pSand.maxSlp = .5;
pSand.cv = .5;

pGrass = pDefault;
pGrass.addNoise = .1;
pGrass.NoiseExp = 20;
pGrass.maxSlp = 10;
pGrass.valRange = 3;
pGrass.alphMin = 1;
pGrass.alphMax = 2;
pGrass.maxAlpha = .3;

pGrass.g.growRate = 1;
pGrass.g.shrinkRate = .1;
pGrass.g.minDamp = .5;
pGrass.g.maxDamp = .8;
pGrass.g.onSand = 1;
pGrass.g.onRock = 0;
pGrass.g.onWater = 0;


pWater = pDefault;
pWater.addNoise = 0;
pWater.NoiseExp = 1;
pWater.cv = .01;
pWater.alphMin = .01;
pWater.alphMax = 1;
pWater.maxAlpha = .5;
pWater.minAlpha = 0;
pWater.valRange = 0;
pWater.moveSand = 1;
pWater.cutRock = 0;

pSilt = pDefault;
pSilt.alphMin = .01;
pSilt.alphMax = 4;
pSilt.maxAlpha = .5;
pSilt.valRange = 0;

pDamp = pDefault;
pDamp.maxSlp = 0;

pBug = pDefault;

rockCol = rand(fSize) * .1+.3;
pRock.color = cat(3,rockCol+.1,rockCol+.05,rockCol);
pSand.color = cat(3,rand(fSize)*.05+.5,rand(fSize)*.05+.5,rand(fSize) * .05 + .4);
pWater.color = cat(3,rand(fSize)*.1 ,rand(fSize)*.1 ,rand(fSize) * .1 + .9);
pSilt.color = cat(3,zeros(fSize)+.5,zeros(fSize)+.3,zeros(fSize));
pDamp.color = cat(3,ones(fSize,fSize,3));

pRock = conditionP(pRock);
pWater = conditionP(pWater);
pSand = conditionP(pSand);
pSilt = conditionP(pSilt);
pGrass = conditionP(pGrass);
pDamp = conditionP(pDamp);


%% Set up Figure
fig = gcf;
fig.Color = [0 0 0];
ax = gca;
cla(ax)
ax.Box = 'on';
ax.NextPlot = "add";
axis(ax,'equal')
ax.Clipping = 'off';
ax.Color = [.02 .02 .04];
ax.Visible = 0;
ax.XLim = [1 fSize];
ax.YLim = [1 fSize];
ax.ZLim = [1 128];

%% Set up sun
sun = light(ax);
sun.Color = [1 1 .5];
moon = light(ax);
moon.Color = [.5 .5 1];

%% Initialize fields
grass = rand(fSize).^4 * 1;
water = rand(fSize);
disp('making rock')
[rock nFields] = makeRandTexture(fSize); % get texture
rock = rock * scaleRock;
disp('making sand')
[sand nFields] = makeRandTexture(fSize); % get texture
sand = sand * scaleSand; %scale
silt = zeros(fSize);
damp = zeros(fSize);

if 0 %Start flat
    grass = rand(fSize) + 10;
    sand = rand(fSize) + 10;
    water = rand(fSize) + 10;
    rock = rand(fSize) + 10;
elseif 0 %slant
   rock = repmat([1:fSize]',[1 fSize])/fSize * 150; %slant
    sand = zeros(fSize) + 10;
    water = zeros(fSize);

end


pSand.d = makeRandTexture(fSize) * pSand.maxSlp * 2; % get texture

%pRock.d = repmat(1:fSize,[fSize 1])/fSize * pRock.maxSlp + pRock.maxSlp; %density

%% Initialize surfaces

pGrass = makeSurf(ax,grass,pGrass);
pSand = makeSurf(ax,sand,pSand);
pWater = makeSurf(ax,water,pWater);
pRock = makeSurf(ax,rock,pRock);
pSilt = makeSurf(ax,silt,pSilt);
pDamp = makeSurf(ax,damp,pDamp);

pRock.s.CData = pRock.color;
pRock.s.AmbientStrength = .4;
pRock.s.SpecularStrength = 0;

pSand.s.CData = pSand.color;

pWater.s.CData = pWater.color;
pWater.s.AmbientStrength = .4;
pWater.s.SpecularStrength = 1;

pSilt.s.CData = pSilt.color;
pSilt.s.AmbientStrength = 1;
pSilt.s.SpecularStrength = 0;

pDamp.s.CData = pDamp.color;
pDamp.s.EdgeColor = [0 0 0];
pDamp.s.EdgeAlpha = .1;


pRock.s.Visible = 1;
pWater.s.Visible = 1;
pSand.s.Visible = 1;
pGrass.s.Visible = 1;
pSilt.s.Visible = 1;
pDamp.s.Visible = 0;


%% Make bugs
b.n = 10;
b.maxSearchLength = 10;
b.bx = rand(b.n,1) * fSize;
b.by = rand(b.n,1) * fSize;
b.bz = zeros(b.n,1)+fSize/2;
b.fx = b.bx;
b.fy = b.by;
b.fz = b.bz;

scatBack = scatter3(b.bx,b.by,b.bx,50,'markerfacecolor',[.3 0 0],'MarkerEdgeColor','none');
scatFront = scatter3(b.fx,b.fy,b.bx,20,'markerfacecolor',[.6 0 0],'markeredgecolor','none');
plotBug = plot3([b.bx b.fx]',[b.by b.fy]',[b.bz b.fz]','color',[.4 0 0],'LineWidth',3);

b.search = ones(b.n,1)>0;
b.pull = zeros(b.n,1)>0;

disp('running land')
targetWaterVolume = mean(water(:));
newRock = zeros(fSize);
for r = 1: reps
    oldWater = water; %remember water
    lightangle(sun,r,r*3/showStep);
    lightangle(moon,r+1,r*3/showStep+180);

    %% Bug
    Z = rock + sand;

    %%Change state based on length
    b.length = sqrt((b.fx-b.bx).^2 + (b.fy-b.by).^2);
    tooLong = b.search & (b.length>b.maxSearchLength);
    b.search(tooLong) = 0;
    b.pull(tooLong) = 1;
    tooShort = b.pull & (b.length<1);
    b.pull(tooShort) = 0;
    b.search(tooShort) = 1;
    % disp(sprintf('mean search = %f',mean(b.search)))
    % disp(sprintf('mean pull = %f',mean(b.pull)))

    %%Search
    fx = b.fx + rand(b.n,1)-.5;
    fy = b.fy + rand(b.n,1)-.5;
    b.fx(b.search) = fx(b.search);
    b.fx = min(fSize,max(1,b.fx));
    b.fy = min(fSize,max(1,b.fy));


    %%Pull
    dx = b.fx-b.bx;
    dy = b.fy-b.by;
    dDist = sqrt(dy.^2 + dx.^2);
    bx = b.bx + dx./dDist;
    by = b.by + dy./dDist;
    b.by(b.pull) = by(b.pull);
    b.bx(b.pull) = bx(b.pull);
    b.bx = min(fSize,max(1,b.bx));
    b.by = min(fSize,max(1,b.by));

    %%Show bugs
    bInd = sub2ind([fSize fSize],round(b.by),round(b.bx));
    b.bz = Z(bInd);
    fInd = sub2ind([fSize fSize],round(b.fy),round(b.fx));
    b.fz = Z(fInd);
    scatBack.XData = b.bx;
    scatBack.YData = b.by;
    scatBack.ZData = b.bz;
    scatFront.XData = b.fx;
    scatFront.XData = b.fx;
    scatFront.YData = b.fy;
    scatFront.ZData = b.fz;
    delete(plotBug)
    plotBug = plot3([b.bx b.fx]',[b.by b.fy]',[b.bz b.fz]','color',[.4 0 0],'LineWidth',3);



    %% Change water
    %%Evaporate to target
    water = max(0,water - pRain.evaporate);
    if pRain.table
        landZ = rock + sand;
        medLand = median(landZ(:));
        waterZ = rock + sand + water;
        medWater = median(waterZ(water>1));
        if medWater > medLand
            disp('Draining water...')
            water = water - (medWater - medLand) * .1;
        end
    end
    %water = water - (mean(water(:))-targetWaterVolume) * .01;
    %%rain
    if pRain.on  
    if (sin(r/pRain.cycleTime))> pRain.cycleSin
        rain = rand(fSize)<pRain.density;
        water = water + rain .* rand(fSize) * pRain.dropSize;
    end
    end
    damp = min(1,damp * .99 + min(1,water) * .01);

    %% Grow grass
    growField = (damp>pGrass.g.minDamp) & (damp<pGrass.g.maxDamp);
    if ~pGrass.g.onWater
        growField(water>1) = 0;
    end
    if ~pGrass.g.onRock
        growField(sand<=1) = 0;
    end
    grass(growField) = grass(growField) + pGrass.g.growRate;
    grass(~growField) = grass(~growField) - pGrass.g.shrinkRate;
    grass = max(0,grass);
    grass = min(grass,pGrass.valRange);

    %% Waterfall
    if 0
        water(round(fSize*3/5),round(fSize/2)) = ...
            water(round(fSize/2),round(fSize/2)) + 1;
    end

    %% EarthQuake
    if 1
        if rand < 0.001
            disp('Earthquake!')
            [freshRock nFields] = makeRandTexture(fSize); % get texture
            newRock = newRock + freshRock * scaleRock;
        end
        maxRock = max(newRock(:));
        if maxRock>0
            shiftRock = max(0,newRock-maxRock+1);
            rock = rock+shiftRock;
            newRock = newRock - shiftRock;
            if min(rock(:))>1 %settle
                rock = rock-1;
            end
        end
    end



    %% Change colors
    %%Change grass color
    greenGrass = pGrass.s.CData(:,:,2);
    greenGrass = greenGrass + randn(fSize)*.1;
    greenGrass(greenGrass < 0.4) = .4;
    greenGrass(greenGrass > 0.6) = .6;
    pGrass.s.CData(:,:,2) = greenGrass;
    depth = repmat(min(water,5)/5,[1 1 3]);
    % scaledColor = 1 - (1-pWater.color).* repmat(depth,[1 1 3]);
    scaledColor = (pWater.color * 0 + .5) .* (1-depth) + ...
        (pWater.color .* depth);
    pWater.s.CData = scaledColor;


    %% Shuffle fields
    rock = shuField(rock,rock * 0, pRock);
    sand = shuField(sand,rock,pSand);
    [water m] = shuField(water,sand + rock,pWater);
    totV = abs(m.v1a) + abs(m.v1b) + abs(m.v2a) + abs(m.v2b) + ...
        abs(m.h1a) + abs(m.h1b) + abs(m.h2a) + abs(m.h2b);
    silt = shuField(silt,sand+rock,pSilt);
    grass = shuField(grass,sand*0,pGrass);
    damp = shuField(damp,(sand + rock) * .01,pDamp);

    %% Lift silt (proportional to turbulance)
    maxWat = min(water,oldWater) + totV;
    fracWaterMove = max(0,totV./maxWat);
    turbulance = totV .* fracWaterMove;
    liftSand = turbulance .* rand(fSize) * pWater.moveSand;
    liftSand = min(sand,liftSand);
    sand = sand - liftSand;
    silt = silt + liftSand;

    %% Drop silt (constant)
    dropSilt = min(silt,silt * siltSettleFrac);
    dropSilt = dropSilt + max(0,silt-water);
    %dropSilt = dropSilt .* (1-fracWaterMove);
    silt = silt - dropSilt;
    sand = sand + dropSilt;


    %% Cut rock
    hitsRock = abs(totV) .* (sand<=0);
    cutRock = hitsRock * pWater.cutRock;
    cutRock = min(cutRock,rock);
    rock = rock-cutRock;
    sand = sand+cutRock;




    %% Render
    if mod(r,showStep)==0
        pRock = surfField(rock+1,rock*0,pRock);
        pSand = surfField(sand,rock,pSand);
        pWater = surfField(water,rock+sand ,pWater);
        pGrass = surfField(grass - pGrass.alphMin ,rock + sand,pGrass);
        pSilt = surfField(silt,rock + sand,pSilt);
        pDamp = surfField(damp * 10,damp*0+1,pDamp);
        drawnow
    end
end

end

function[field m] = shuField(rawField,base,p)

rawField(rawField<0) = 0;

field = rawField + base;
sand = base;

%%Add noise
if p.addNoise
    newNoise = rand(p.fSize)*2-1;
    newNoise = abs(newNoise.^p.addNoiseExp) .* newNoise./abs(newNoise);
    field = field + newNoise * p.addNoise;
end

%%Scale field
if p.valRange
    minV = min(field(:));
    maxV = max(field(:));
    rangeV = maxV-minV;
    scaleV = p.valRange/rangeV;
    scaleV = ((scaleV-1)/100)+1;
    field = (field-minV) * scaleV + minV;

    %%Offset field
    dif = minV - p.valMin;
    field = field - dif/10;
end

doneBone = [1 1];
while sum(doneBone)  %alternate


    %%Move chunks vertical
    if rand<.5
        doneBone(1) = 0;
        sField = circshift(field,1,1);
        difField = sField - field;
        m.v1a = (difField - p.d) * p.moveFrac .* rand(p.fSize); %Shifted is bigger, give to unShifted
        m.v1b = (-difField - p.d) * p.moveFrac .* rand(p.fSize) * -1; %Shifted is smaller, take from unshifted
        m.v1a = min(m.v1a, circshift(rawField,1,1));
        m.v1b = -min(-m.v1b, rawField);
        m.v1a(m.v1a<0) = 0;
        m.v1b(m.v1b>0) = 0;
        m.v2a = circshift(m.v1a,-1,1) * -1; %Shifted is bigger, take from shifted
        m.v2b = circshift(m.v1b,-1,1) * -1; %Shifted is smaller, give to shifted
        mv = m.v1a + m.v1b + m.v2a + m.v2b;
        field = field + mv;
    end

    %%Move chuncks horizontal
    if rand<.5
        doneBone(2) = 0;
        sField = circshift(field,1,2);
        difField = sField - field;
        m.h1a = (difField - p.d) * p.moveFrac .* rand(p.fSize);
        m.h1b = (-difField - p.d) * p.moveFrac .* rand(p.fSize) * -1 ;
        m.h1a = min(m.h1a, circshift(rawField,1,2));
        m.h1b = -min(-m.h1b, rawField);
        m.h1a(m.h1a<0) = 0;
        m.h1b(m.h1b>0) = 0;
        m.h2a = circshift(m.h1a,-1,2) * -1;
        m.h2b = circshift(m.h1b,-1,2) * -1;
        mh = m.h1a + m.h1b + m.h2a + m.h2b;
        field = field + mh;
    end
end %Finished Bones

field = field - base;
m.totMove = mv + mh;

end

function[p] = surfField(field,base,p)

field = max(0,field);
p.s.ZData = field+base;

aField = max(0,field - p.alphMin);
aField = aField / (p.alphMax-p.alphMin);
aField = aField *  (p.maxAlpha - p.minAlpha) + p.minAlpha;
aField = min(p.maxAlpha,max(p.minAlpha,aField));
%aField(field==0) = 0;
p.s.AlphaData = aField;


end

function[p] = makeSurf(ax,field,p)

p.s = surf(ax,field);
p.s.CDataMapping = 'direct';
p.s.CData = cat(3,field*0,field*0+rand(p.fSize),field*0);
p.s.FaceAlpha = 'flat';
p.s.EdgeAlpha = 'flat';
p.s.EdgeColor = 'none';
p.s.FaceLighting = 'gouraud';
p.s.AmbientStrength = 1;
p.s.SpecularStrength = 0;
p.s.AlphaData = ones(p.fSize)*100;
p.s.AlphaDataMapping = 'none';
p.s.BackFaceLighting = 'unlit';

end

function[p] = conditionP(p);
p.d = zeros(p.fSize)+p.maxSlp;
end
