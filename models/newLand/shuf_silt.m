function[] = shuffleFields()

fSize = 256;
reps = 10000000;
showStep = 1;
cv = 1; %chunk value

addBug = 30;
bSpeed = .1;
siltSettleFrac = 0.001;

%%Make field parameters
pDefault.cv = 1;
pDefault.maxSlp = 0;
pDefault.addNoise = 0;
pDefault.addNoiseExp = 10;
pDefault.fSize = fSize;
pDefault.valMin = 0;
pDefault.valRange = 0;
pDefault.alphMin = 0;
pDefault.maxAlpha = 1;
pDefault.alphRange = 0.01;
pDefault.moveFrac = .5;
pDefault.d = ones(fSize) * pDefault.maxSlp;


pRock = pDefault;
pRock.valRange = 0;
pRock.maxSlp = .5;
pRock.cv = .5;

pSand = pDefault;
pSand.valRange = 0;
pSand.maxSlp = .5;
pSand.cv = .5;

pGrass = pDefault;
pGrass.addNoise = 1;
pGrass.NoiseExp = 20;
pGrass.maxSlp = 10;
pGrass.valRange = 30;
pGrass.alphMin = 5;
pGrass.alphRange = 10;
pGrass.maxAlpha = .2;

pWater = pDefault;
pWater.addNoise = 0;
pWater.NoiseExp = 1;
pWater.cv = .01;
pWater.alphMin = .01;
pWater.alphRange = 4;
pWater.maxAlpha = .3;
pWater.valRange = 0;
pWater.moveSand = .9;
pWater.cutRock = 0;

pSilt = pDefault;
pSilt.alphMin = .01;
pSilt.alphRange = 4;
pSilt.maxAlpha = .8;
pSilt.valRange = 0;

pDamp = pDefault;
pDamp.maxSlp = 0;

pBug = pDefault;

rockCol = rand(fSize) * .1+.3;
pRock.color = cat(3,rockCol,rockCol,rockCol+.1);
pSand.color = cat(3,rand(fSize)*.1+.5,rand(fSize)*.1+.5,rand(fSize)*.45);
pWater.color = cat(3,rand(fSize)*.1 ,rand(fSize)*.1 ,rand(fSize) * .1 + .9);
pSilt.color = cat(3,zeros(fSize)+.2,zeros(fSize)+.1,zeros(fSize));

pRock = conditionP(pRock);
pWater = conditionP(pWater);
pSand = conditionP(pSand);
pSilt = conditionP(pSilt);
pGrass = conditionP(pGrass);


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
ax.Visible = 1;
ax.XLim = [1 fSize];
ax.YLim = [1 fSize];
ax.ZLim = [1 256];

%% Set up sun
sun = light(ax);
sun.Color = [1 1 .5];
moon = light(ax);
moon.Color = [.4 .4 .5] * .1;

%% Initialize surfaces
grass = rand(fSize).^4 * 1;
water = rand(fSize);
disp('making rock')
[rock nFields] = makeRandTexture(fSize); % get texture
rock = rock * 5;
disp('making sand')
[sand nFields] = makeRandTexture(fSize); % get texture
sand = sand * 5; %scale
%sand = sand + repmat([1:fSize]',[1 fSize])/fSize * 50; %slant
silt = zeros(fSize);

if 0 %Start flat
    grass = rand(fSize) + 10;
    sand = rand(fSize) + 10;
    water = rand(fSize) + 10;
    rock = rand(fSize) + 10;
end

pRock.d = repmat(1:fSize,[fSize 1])/fSize * pRock.maxSlp + pRock.maxSlp; %density

pGrass = makeSurf(ax,grass,pGrass);
pSand = makeSurf(ax,sand,pSand);
pWater = makeSurf(ax,water,pWater);
pRock = makeSurf(ax,rock,pRock);
pSilt = makeSurf(ax,silt,pSilt);

pRock.s.CData = pRock.color;
pRock.s.AmbientStrength = .4;
pRock.s.SpecularStrength = 0;

pSand.s.CData = pSand.color;

pWater.s.CData = pWater.color;
pWater.s.AmbientStrength = .6;
pWater.s.SpecularStrength = .8;

pSilt.s.CData = pSilt.color;
pWater.s.AmbientStrength = .4;
pWater.s.SpecularStrength = 0;

% pRock.s.Visible = "off";
% pWater.s.Visible = "off";
% pSand.s.Visible = "off";
% pGrass.s.Visible = "off";


%% Make bug
bx = round(fSize)/2;
bvx = 0;
by = round(fSize)/2;
bvy = 0;

disp('running land')
targetWaterVolume = mean(water(:));
for r = 1: reps
    oldWater = water; %remember water
    lightangle(sun,r,r*3/showStep);
    lightangle(moon,r,r*3/showStep+180);

    % %%Bug
    % bvx = bvx*.99 + randn * bSpeed;
    % bvy = bvy*.99 + randn * bSpeed;
    % bx = bx + bvx;
    % by = by + bvy;
    % bx(bx<1) = fSize;
    % bx(bx>fSize) = 1;
    % by(by<1) = fSize;
    % by(by>fSize) = 1;
    % field(round(by),round(bx)) = field(round(by),round(bx)) + cv * addBug;
    %

    %% Change water
    water = water - (mean(water(:))-targetWaterVolume) * .001;
    if rand < .001
        %%Rain
        water = water + rand(fSize) * 10;
    end
    

    %% Waterfall
    if 0
        water(round(fSize*4/5),round(fSize/2)) = ...
            water(round(fSize/2),round(fSize/2)) + 100;
    end


    %% Change colors
    %%Change grass color
    greenGrass = pGrass.s.CData(:,:,2);
    greenGrass = greenGrass + randn(fSize)*.1;
    greenGrass(greenGrass < 0.4) = .4;
    greenGrass(greenGrass > 0.6) = .6;
    pGrass.s.CData(:,:,2) = greenGrass;
    aField = max(0,grass - pGrass.alphMin);
    aField = min(1,aField / pGrass.alphRange );
    pGrass.s.AlphaData = aField *  pGrass.maxAlpha;

    %%Change water color
    aField = max(0,water - pWater.alphMin);
    aField = min(1,aField / pWater.alphRange );
    pWater.s.AlphaData = aField *  pWater.maxAlpha;

    %%Change silt color
    aField = max(0,silt - pSilt.alphMin);
    aField = aField / pSilt.alphRange;
    pSilt.s.AlphaData = aField * pSilt.maxAlpha;


    %% Gravity
    rock = shuField(rock,rock * 0, pRock);
    sand = shuField(sand,rock,pSand);
    [water m] = shuField(water,sand + rock,pWater);
    water(water<.001) = .001;
    totV = abs(m.v1a) + abs(m.v1b) + abs(m.v2a) + abs(m.v2b) + ...
        abs(m.h1a) + abs(m.h1b) + abs(m.h2a) + abs(m.h2b);
    silt = shuField(silt,sand+rock,pSilt);
    grass = shuField(grass,sand*0,pGrass);
    
    
    %% Lift silt (proportional to turbulance)
    maxWat = min(water,oldWater) + totV;
    fracWaterMove = totV./maxWat;
    turbulance = totV .* fracWaterMove;
    liftSand = turbulance .* rand(fSize) * pWater.moveSand;
    liftSand = min(sand,liftSand);
    sand = sand - liftSand;
    silt = silt + liftSand;
    
    %% Drop silt (constant)
    dropSilt = min(silt,silt * siltSettleFrac + max(0,silt-water));
    silt = silt - dropSilt;
    sand = sand + dropSilt;
    disp(sprintf('sum silt = %0.0f',sum(silt(:))))
   

    %% Cut rock
    hitsRock = abs(totV) .* (sand<=0);
    cutRock = hitsRock * pWater.cutRock;
    cutRock = min(cutRock,rock);
    rock = rock-cutRock;
    sand = sand+cutRock;

    if mod(r,showStep)==0
        %%Render
        pRock = surfField(rock,rock*0,pRock);
        pSand = surfField(sand,rock,pSand);
        pWater = surfField(water,rock+sand,pWater);
        pGrass = surfField(grass - pGrass.alphMin ,rock + sand,pGrass);
        pSilt = surfField(silt,rock + sand + .01,pSilt);

        sum(sand(:))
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

%%Move chunks vertical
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

%%Move chuncks horizontal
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

field = field - base;

m.totMove = mv + mh;

end

function[p] = surfField(field,base,p)

% if p.alphRange
%     aField = (field - p.alphMin)/p.alphRange;
%     aField(aField<0) = 0;
%     p.s.AlphaData = aField * 100;
% end
p.s.ZData = field+base;
%p.s.CData = field;
%p.s.EdgeColor = 'interp';
end

function[p] = makeSurf(ax,field,p)

p.s = surf(ax,field);
p.s.CDataMapping = 'direct';
p.s.CData = cat(3,field*0,field*0+rand(p.fSize),field*0);
p.s.FaceAlpha = 'flat';
p.s.EdgeAlpha = 'flat';
p.s.EdgeColor = 'none';
p.s.FaceLighting = "gouraud";
p.s.AmbientStrength = .9;
p.s.SpecularStrength = 0;
p.s.AlphaData = ones(p.fSize)*100;
p.s.AlphaDataMapping = 'none';
p.s.BackFaceLighting = 'unlit';

end

function[p] = conditionP(p);
p.d = zeros(p.fSize)+p.maxSlp;
end
