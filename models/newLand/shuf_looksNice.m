function[] = shuffleFields()

fSize = 300;
reps = 10000000;
showStep = 1;
cv = 1; %chunk value

addBug = 30;
bSpeed = .1;

%%Make field parameters
pDefault.cv = 1;
pDefault.maxSlp = 3;
pDefault.addNoise = 0;
pDefault.addNoiseExp = 10;
pDefault.fSize = fSize;
pDefault.valMin = 0;
pDefault.valRange = 0;
pDefault.alphMin = 0;
pDefault.alphRange = 0.01;
pDefault.moveFrac = .5;

pRock = pDefault;

pSand = pDefault;
pSand.valRange = 0;
pSand.maxSlp = .5;
pSand.cv = .5;

pGrass = pDefault;
pGrass.addNoise = 1;
pGrass.NoiseExp = 20;
pGrass.maxSlp = 10;
pGrass.valRange = 30;
pGrass.alphMin = 0;
pGrass.alphRange = 100;

pWater = pDefault;
pWater.maxSlp = 0;
pWater.addNoise = 0;
pWater.NoiseExp = 1;
pWater.cv = .01;
pWater.alphMin = 2;
pWater.alphRange = 4;
pWater.valRange = 0;
pWater.moveSand = .3;

pBug = pDefault;

%% Set up Figure
fig = gcf;
fig.Color = [0 0 0];
ax = gca;
cla(ax)
ax.Box = 'on';
ax.NextPlot = "add";
axis(ax,'equal')
ax.Clipping = 'off';

%% Set up sun
sun = light(ax);
sun.Color = [1 1 .5];
moon = light(ax);
moon.Color = [.4 .4 .5] * .1;

grass = rand(fSize).^4 * 1;
water = rand(fSize);
[rock nFields] = makeRandTexture(fSize); % get texture
rock = rock * 1; 
[sand nFields] = makeRandTexture(fSize); % get texture
sand = sand * 10; %scale
%sand = sand + repmat([1:fSize]',[1 fSize])/fSize * 50; %slant
silt = zeros(fSize);

if 0 %Start flat
    grass = rand(fSize) + 10;
    sand = rand(fSize) + 10;
    water = rand(fSize) + 10;
    rock = rand(fSize) + 10;
end

pGrass.d = ones(fSize) * pGrass.maxSlp;
pSand.d = repmat(1:fSize,[fSize 1])/fSize * pSand.maxSlp + pSand.maxSlp; %density
%pSand.d = ones(fSize) * pSand.maxSlp;
pWater.d = ones(fSize) * pWater.maxSlp;

pGrass = makeSurf(ax,grass,pGrass);
pSand = makeSurf(ax,sand,pSand);
pWater = makeSurf(ax,water,pWater);
pRock = makeSurf(ax,rock,pRock);

rockCol = rand(fSize) * .1+.1;
pRock.s.CData = cat(3,rockCol,rockCol,rockCol+.02);
pRock.s.AmbientStrength = .4;
pRock.s.SpecularStrength = 0;

pSand.s.CData = cat(3,rand(fSize)*.1+.3,rand(fSize)*.1+.3,rand(fSize)*.1);

pWater.s.CData = cat(3,rand(fSize)*.1+.1,rand(fSize)*.1+.1,rand(fSize)*.1+.6);
pWater.s.FaceAlpha = .6;
pWater.s.AmbientStrength = .2;
pWater.s.SpecularStrength = .8;

ax.Color = [0 0 .3];
ax.XLim = [1 fSize];
ax.YLim = [1 fSize];
ax.ZLim = [0 200];

%% Make bug
bx = round(fSize)/2;
bvx = 0;
by = round(fSize)/2;
bvy = 0;

targetWaterVolume = mean(water(:));
for r = 1: reps

    lightangle(sun,0,r*3/showStep);
    lightangle(moon,0,r*3/showStep+180);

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

    % %%Change water
    water = water - (mean(water(:))-targetWaterVolume) * .01;
    if rand < .001
        %%Rain
        water = water + rand(fSize) * 10;
    end
        
        %%Waterfall
        if 0
        water(round(fSize*4/5),round(fSize/2)) = ...
            water(round(fSize/2),round(fSize/2)) + 100;
        end
   

    %%Change grass
    greenGrass = pGrass.s.CData(:,:,2);
    greenGrass = greenGrass + randn(fSize)*.1;
    greenGrass(greenGrass < 0.4) = .4;
    greenGrass(greenGrass > 0.6) = .6;
    pGrass.s.CData(:,:,2) = greenGrass;

    %%Gravity
    grass = shuField(grass,sand*0,pGrass);
    sand = shuField(sand,sand*0,pSand);
    [water totV] = shuField(water,sand,pWater);
   
    %%Lift silt
    fracWaterMove = totV./water;
    if sum(fracWaterMove(:)>1), 'bark',end
    moveSand = abs(fracWaterMove) .* rand(fSize) * pWater.moveSand;
    moveSand = min(sand,moveSand);
    moveSand(moveSand<0) = 0;
    sand = sand - moveSand;
    silt = silt + moveSand;
    %%Move silt
    silt = silt + fracWaterMove .* silt;

    %%Drop silt
    silty = silt./water;
    dropSilt = (totV == 0) * pWater.moveSand .* silt;
    silt = silt - dropSilt;
    sand = sand + dropSilt;
    
    
    
    %%Cut rock
    hitsRock = abs(totV) .* (sand<=0);
    cutRock = hitsRock * pWater.moveSand/10;
    cutRock = min(cutRock,rock);
    rock = rock-cutRock;
    sand = sand+cutRock;

    if mod(r,showStep)==0
        %%Render
        pRock = surfField(rock,rock*0,pRock);
        pSand = surfField(sand,rock,pSand);
        pWater = surfField(water,rock+sand,pWater);
        pGrass = surfField(grass-mean(grass)+2,rock + sand,pGrass);

        sum(water(:))
        drawnow
    end
end

end

function[field totMove] = shuField(rawField,base,p)

rawField(rawField<-1) = -1;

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

totMove = mv + mh;

end

function[p] = surfField(field,base,p)

if p.alphRange
    aField = (field - p.alphMin)/p.alphRange;
    aField(aField<0) = 0;
    p.s.AlphaData = aField * 100;
end
p.s.ZData = field+base;
%p.s.CData = field;
%p.s.EdgeColor = 'interp';
end

function[p] = makeSurf(ax,field,p)

p.s = surf(ax,field);
p.s.CDataMapping = 'direct';
p.s.CData = cat(3,field*0,field*0+rand(p.fSize),field*0);
p.s.FaceAlpha = .1;
p.s.EdgeColor = 'none';
p.s.FaceLighting = "gouraud";
p.s.AmbientStrength = .9;
p.s.SpecularStrength = 0;
p.s.AlphaData = ones(p.fSize)*100;
p.s.AlphaDataMapping = 'direct';
p.s.FaceAlpha = 'flat';

end