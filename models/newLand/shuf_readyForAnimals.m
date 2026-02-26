function[] = shuffleFields()

%{

To Do:
    Figure out why no rivers are forming
    Grass should reduce water errosion


%}

fSize = 256; %128 = fast, 256 = standard
%fSize = 128; %128 = fast, 256 = standard
reps = 10000000;
showStep = 1;
cv = 1; %chunk value

showSurf.rock = 1;
showSurf.water = 1;
showSurf.sand = 1;
showSurf.grass = 1;
showSurf.slurry = 0;
showSurf.silt = 0;
showSurf.damp = 0;
showSurf.wind = 0;
showSurf.dust = 0;
showSurf.dirt = 0;


%% Make it Rain
pRain.on = 1;
pRain.cycleTime = 100;
pRain.cycleSin = .9;
pRain.density = .01;
pRain.dropSize = 3;
pRain.evaporate = .005;
pRain.table = 1; %0 to inactivate, 1 to reduce water level when it exceded median

events.earthquakes = 1/1000; %Probability of an earthquake each itteration
events.windStorm = 1/1000; %Probability of a windstorm

mech.siltSettleFrac = 0.001; % fraction of slurry that settles each itteration
mech.slurrySettleFrac = 0.001; % fraction of slurry that settles each itteration
mech.windSettleFrac = 0.05; % fraction of height of wind assigned by ground level each itteration
mech.keepDampFrac = .99;
mech.waterToDampFrac = .1;
mech.dampFollowsGroundFrac = .1;
mech.dustFollowsGroundFrac = .1;


%% Make field parameters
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
pRock.maxSlp = 5;
pRock.cv = .5;
pRock.make.scale = 50;
pRock.make.pass = 'none'; %Shift frequencies
pRock.make.exp = 1;

pSand = pDefault;
pSand.valRange = 0;
pSand.alphMin = 0;
pSand.minAlpha = 1;
pSand.alphMax = 1;
pSand.maxAlph = 1;
pSand.maxSlp = .5;
pSand.cv = .5;
pSand.sandToRockFreq = .1;
pSand.maxSandDepth = 20; %depth at which sand starts turning into rock
pSand.sandToRockSize = 1;
pSand.make.scale = 20;
pSand.make.pass = 'none';
pSand.make.exp = 1;

%%Grass
pGrass = pDefault;
pGrass.addNoise = .01;
pGrass.NoiseExp = 20;
pGrass.maxSlp = 10;
pGrass.valRange = 3;
pGrass.alphMin = 1;
pGrass.alphMax = 2;
pGrass.maxAlpha = .3;
pGrass.waterErosionFraction = .2; %Reduction of water erosion when grass is present


pGrass.g.growRate = .03;
pGrass.g.shrinkRate = .01;
pGrass.g.minDamp = .5;
pGrass.g.maxDamp = .95;
pGrass.g.onSand = 1;
pGrass.g.onRock = 0;
pGrass.g.onWater = 0;

pSoil = pDefault;
pSoil.maxSlp = 25;
pSoil.valRange = 10;

%%Water
pWater = pDefault;
pWater.addNoise = 0;
pWater.NoiseExp = 1;
pWater.cv = .01;
pWater.alphMin = .01;
pWater.alphMax = 1;
pWater.maxAlpha = .5;
pWater.minAlpha = 0;
pWater.valRange = 0;
pWater.moveSand = .5;
pWater.moveSoil = .5;
pWater.cutRock = 0.01;

pSlurry = pDefault;
pSlurry.maxSlp = 0;
pSlurry.alphMin = .01;
pSlurry.alphMax = 4;
pSlurry.maxAlpha = .5;
pSlurry.valRange = 0;

pSilt = pSlurry;

pDamp = pDefault;
pDamp.maxSlp = 0;

pWind = pDefault;
pWind.maxAlpha = .2;
pWind.minAlpha = .2;
pWind.on = .4;
pWind.x = .3;
pWind.y = 2;
pWind.sand = .1;
pWind.soil = .1;
pWind.rock = .001;
pWind.water = 0;
pWind.reach = 50; % at what difference between wind height and ground level does wind have no effect

pDust = pDefault;
pDust.maxSlp = 0;
pDust.maxAlpha = .2;
pDust.minAlpha = 0;
pDust.alphaMin = .1;
pDust.alphaMax = 3;

pBug = pDefault;

rockCol = rand(fSize) * .1+.3;
pRock.color = cat(3,rockCol + .1,rockCol,rockCol+.05);
pSand.color = cat(3,rand(fSize)*.05+.5,rand(fSize)*.05+.5,rand(fSize) * .05 + .4);
pWater.color = cat(3,rand(fSize)*.1 ,rand(fSize)*.1 ,rand(fSize) * .1 + .9);
pSlurry.color = cat(3,zeros(fSize)+.5,zeros(fSize)+.4,zeros(fSize)+.3);
pSilt.color = cat(3,zeros(fSize)+.5,zeros(fSize)+.3,zeros(fSize));
pDamp.color = ones(fSize,fSize,3);
pWind.color = ones(fSize,fSize,3);
pDust.color = pSand.color;
pSoil.color = cat(3,zeros(fSize)+.3,zeros(fSize)+.25,...
    zeros(fSize)+.2);


pRock = conditionP(pRock);
pWater = conditionP(pWater);
pSand = conditionP(pSand);
pSlurry = conditionP(pSlurry);
pSilt= conditionP(pSilt);
pGrass = conditionP(pGrass);
pDamp = conditionP(pDamp);
pWind = conditionP(pWind);
pDust = conditionP(pDust);

%% Shape events
windStorm.strength = 100;
windStorm.duration = 100;
windStorm.counter = 0;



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
view(ax,150,20);
ax.CameraPositionMode = "auto";
% ax.CameraPosition = [-1071   -704    710];

%% Set up sun
sun = light(ax);
sun.Color = [1 1 .5];
moon = light(ax);
moon.Color = [.5 .5 1];

%% Initialize fields
grass = rand(fSize).^4 * 1;
water = rand(fSize);
disp('making rock')
[rock nFields] = makeRandTexture(fSize,pRock.make.pass,pRock.make.exp); % get texture
rock = rock * pRock.make.scale;
disp('making sand')
[sand nFields] = makeRandTexture(fSize,pSand.make.pass,pSand.make.exp); % get texture
sand = sand * pSand.make.scale; %scale
slurry = zeros(fSize);
silt = zeros(fSize);
damp = zeros(fSize);
wind = zeros(fSize);
dust = zeros(fSize);
soil = zeros(fSize);
dirt = zeros(fSize); %Airbor soil

if 0 %Start flat
    grass = rand(fSize) + 10;
    sand = rand(fSize) + 10;
    water = rand(fSize) + 10;
    rock = rand(fSize) + 10;
elseif 0 %slant
    rock = repmat([1:fSize]',[1 fSize])/fSize * 150; %slant
    sand = zeros(fSize) + 10;
    water = zeros(fSize);
elseif 0 % test wind
    pRain.dropSize = 0;
    water = zeros(fSize);
    rock = zeros(fSize) + 100;
    sand = zeros(fSize);
    sand(round(fSize/2),round(fSize/2)) = 2000;
    rock(round(fSize/2),round(fSize/2)) = rock(round(fSize/2),round(fSize/2)) + 20;

end

%%Density
%pSand.d = makeRandTexture(fSize) * pSand.maxSlp * 2; % get texture
%pRock.d = repmat(1:fSize,[fSize 1])/fSize * pRock.maxSlp + pRock.maxSlp; %density

%% Initialize surfaces

pGrass = makeSurf(ax,grass,pGrass);
pSand = makeSurf(ax,sand,pSand);
pWater = makeSurf(ax,water,pWater);
pRock = makeSurf(ax,rock,pRock);
pSlurry = makeSurf(ax,slurry,pSlurry);
pSilt = makeSurf(ax,silt,pSilt);
pDamp = makeSurf(ax,damp,pDamp);
pWind = makeSurf(ax,wind,pWind);
pDust = makeSurf(ax,dust,pDust);

pRock.s.CData = pRock.color;
pRock.s.AmbientStrength = .4;
pRock.s.SpecularStrength = 0;

pSand.s.CData = pSand.color;

pWater.s.CData = pWater.color;
pWater.s.AmbientStrength = .4;
pWater.s.SpecularStrength = 1;

pSlurry.s.CData = pSlurry.color;
pSlurry.s.AmbientStrength = 1;
pSlurry.s.SpecularStrength = 0;

pSilt.s.CData = pSilt.color;
pSilt.s.AmbientStrength = 1;
pSilt.s.SpecularStrength = 0;

pDamp.s.CData = pDamp.color;
pDamp.s.EdgeColor = [0 0 0];
pDamp.s.EdgeAlpha = .1;

pWind.s.CData = pDamp.color;
pDust.s.CData = pDust.color;

pRock.s.Visible = showSurf.rock;
pWater.s.Visible = showSurf.water;
pSand.s.Visible = showSurf.sand;
pGrass.s.Visible = showSurf.grass;
pSlurry.s.Visible = showSurf.slurry;
pSilt.s.Visible = showSurf.silt;
pDamp.s.Visible = showSurf.damp;
pWind.s.Visible = showSurf.wind;
pDust.s.Visible = showSurf.dust;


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
tilt = zeros(fSize);

%% Remember starting variables
oldPWind = pWind;

%% Run Land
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

    %%Evaporate
    water = max(0,water - pRain.evaporate);

    %%Check Water table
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

    %%Rain
    if pRain.on
        if (sin(r/pRain.cycleTime))> pRain.cycleSin
            rain = rand(fSize)<pRain.density;
            water = water + rain .* rand(fSize) * pRain.dropSize;
        end
    end
    damp = min(1,damp * mech.keepDampFrac + min(1,water) * mech.waterToDampFrac);

    %% Change grass
    soil = max(0,soil);
    grass = max(0,grass);

    growField = (damp>pGrass.g.minDamp) & (damp<pGrass.g.maxDamp);
    if ~pGrass.g.onWater
        growField(water>1) = 0;
    end
    if ~pGrass.g.onRock
        growField(sand<=1) = 0;
    end
    growRate = growField * pGrass.g.growRate;
    addSoil = min(soil,growRate .* soil);
    grass = grass + growRate + addSoil;
    soil = soil - addSoil;
    shrinkGrass = ~growField .* pGrass.g.shrinkRate;
    shrinkGrass = min(grass,shrinkGrass);
    grass = grass - shrinkGrass;
    soil = soil + shrinkGrass;
    dropGrass = max(0,grass-pGrass.valRange);
    grass = grass-dropGrass;
    soil = soil + dropGrass;
    grass = min(grass,pGrass.valRange);
    soil = min(pSoil.valRange,soil);

    %% Waterfall
    if 0
        water(round(fSize*3/5),round(fSize/2)) = ...
            water(round(fSize/2),round(fSize/2)) + 1;
    end

    %% Events
    %%EarthQuake
    if rand < events.earthquakes
        disp('Earthquake!')
        [freshRock nFields] = makeRandTexture(fSize,pRock.make.pass,pRock.make.exp); % get texture
        freshRock = freshRock * pRock.make.scale;
        newRock = newRock + freshRock;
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

    %%WindStorm
    if rand < events.windStorm %Start windstorm
        disp('Wind Storm!')
        windStorm.counter = windStorm.duration * 2 * rand;
        pWind.on = 1;
        pWind.maxAlpha = .2;
        pWind.minAlpha = .2;
        pWind.s.Visible = 1;
        pWind.x = (ceil(rand*2)-1) * windStorm.strength;
        pWind.y = (ceil(rand*2)-1) * windStorm.strength;
    end
    if windStorm.counter>0 %Change Wind
        windStorm.counter = windStorm.counter - 1;
        if windStorm.counter<0 %reset if over
            pWind.s.Visible = showSurf.wind;
            pWind = oldPWind;
            disp('Wind storm is over.')
        end
    end



%% Change rock

%Settle rock
minRock = min(rock(:));
difRock = 10-minRock;
rock = rock + difRock/1000;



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

soilCol = repmat(min(1,max(0,soil/pSoil.valRange)),[1 1 3]);
pSand.s.CData = (pSand.color .* (1-soilCol)) + (pSoil.color .* soilCol);

%% Wind
if pWind.on
    Z = rock + sand + water;
    if rand< abs(pWind.x)
        wind = circshift(wind,pWind.x/abs(pWind.x),2);
        dust = circshift(dust,pWind.x/abs(pWind.x),2);
    end
    if rand < abs(pWind.y)
        wind = circshift(wind,pWind.y/abs(pWind.y),1);
        dust = circshift(dust,pWind.y/abs(pWind.y),1);
    end
    wind = (max(wind,Z) * (1-mech.windSettleFrac)) + (Z * mech.windSettleFrac);

    zDif = wind-Z;
    windIntensity = sqrt((pWind.x.^2 + pWind.y.^2));
    windTurbulance = windIntensity * (1-min(1,zDif/pWind.reach));

    %%Wind lifts sand
    sand = max(0,sand);
    liftDust = (rand(fSize)*100) < (pWind.sand * windIntensity); %rand fraction
    liftDust = liftDust * windIntensity;
    liftDust((water>1) | (grass>1)) = 0;
    liftDust = min(sand,liftDust);
    sand = sand-liftDust;
    dust = dust + liftDust;

    soil = max(0,soil);
    liftDirt = (rand(fSize)*100) < (pWind.soil * windIntensity); %rand fraction
    liftDirt = liftDirt * windIntensity;
    liftDirt((water>1) | (grass>1)) = 0;
    liftDirt = min(soil,liftDirt);
    soil = soil-liftDirt;
    dirt = dirt + liftDirt;


    %%Wind cuts rock
    rock = max(0,rock);
    liftDust = (rand(fSize)*100) < (pWind.rock * windIntensity); %rand fraction
    liftDust = liftDust * windIntensity;
    liftDust((sand>1) | (water>1)) = 0;
    rock = rock-liftDust;
    dust = dust + liftDust;

    %%Dust drops to sand
    dropDust = dust * .1;
    sand = sand + dropDust;
    dust = dust - dropDust;

end

%% Sand to rock
sand = max(0,sand);
sandToRock = (sand>pSand.maxSandDepth) .* (rand(fSize) < pSand.sandToRockFreq);
sandToRock = sandToRock  .* rand(fSize);
sand = sand - sandToRock;
rock = rock + sandToRock;

%% Gravity fields / shuffle spread
rock = shuField(rock,rock * 0, pRock);
sand = shuField(sand,rock,pSand);
[water m] = shuField(water,sand + rock,pWater);
totV = abs(m.v1a) + abs(m.v1b) + abs(m.v2a) + abs(m.v2b) + ...
    abs(m.h1a) + abs(m.h1b) + abs(m.h2a) + abs(m.h2b);
slurry = shuField(slurry,sand+rock,pSlurry);
silt = shuField(silt,sand+rock,pSilt);
grass = shuField(grass,sand*0,pGrass);
damp = shuField(damp,(sand + rock) * mech.dampFollowsGroundFrac + randn(fSize)/10,pDamp);
dust = shuField(dust,(sand + rock) * mech.dustFollowsGroundFrac + randn(fSize)/10,pDust);
%soil = shuField(soil,(sand + rock),pSoil);

%% Water lifts and drops slurry and silt
%%Lift slurry (proportional to turbulance)
maxWat = min(water,oldWater) + totV;
fracWaterMove = max(0,totV./maxWat);
turbulance = totV .* fracWaterMove;
liftSand = turbulance .* rand(fSize) * pWater.moveSand;
liftSand(grass>1) = liftSand(grass>1) * pGrass.waterErosionFraction;
liftSand = min(sand,liftSand);
sand = sand - liftSand;
slurry = slurry + liftSand;

liftSoil = turbulance .* rand(fSize) * pWater.moveSoil;
liftSoil(grass>1) = liftSoil(grass>1) * pGrass.waterErosionFraction;
liftSoil = min(soil,liftSoil);
soil = soil - liftSoil;
silt = silt + liftSoil;

%%Drop slurry (constant)
dropSlurry = min(slurry,slurry * mech.slurrySettleFrac);
dropSlurry = dropSlurry + max(0,slurry-water);
%dropSilt = dropSilt .* (1-fracWaterMove);
slurry = slurry - dropSlurry;
sand = sand + dropSlurry;

%%Drop silt (constant)
dropSilt = min(silt,silt * mech.siltSettleFrac);
dropSilt = dropSilt + max(0,silt-water);
%dropSilt = dropSilt .* (1-fracWaterMove);
silt = silt - dropSilt;
soil = soil + dropSilt;


%% Water Cuts rock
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
    if pSlurry.s.Visible, pSlurry = surfField(slurry,rock + sand,pSlurry); end
    if pSilt.s.Visible, pSilt = surfField(silt,rock + sand,pSilt); end
    if pDamp.s.Visible, pDamp = surfField(damp * 10,damp*0+1,pDamp); end
    if pWind.s.Visible, pWind = surfField(wind,wind*0+1,pWind); end
    if pDust.s.Visible, pDust = surfField(dust,wind+1,pDust); end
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
%
% %%Scale field
% if p.valRange
%     minV = min(field(:));
%     maxV = max(field(:));
%     rangeV = maxV-minV;
%     scaleV = p.valRange/rangeV;
%     scaleV = ((scaleV-1)/100)+1;
%     field = (field-minV) * scaleV + minV;
%
%     %%Offset field
%     dif = minV - p.valMin;
%     field = field - dif/10;
% end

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

p.s.FaceAlpha = 'interp';
p.s.FaceColor = 'interp';

end

function[p] = conditionP(p);
p.d = zeros(p.fSize)+p.maxSlp;
end
