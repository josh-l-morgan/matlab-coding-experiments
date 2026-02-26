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
pDefault.valRange = 100;
pDefault.alphMin = 0;
pDefault.alphRange = 0.01;
pDefault.moveFrac = 0.8;
pDefault.movesRock = 0;


pRock = pDefault;
pRock.maxSlp = 1;
pRock.cv = .5;

pGrass = pDefault;
pGrass.addNoise = 1;
pGrass.NoiseExp = 20;
pGrass.maxSlp = 10;
pGrass.valRange = 30;
pGrass.alphMin = 0;
pGrass.alphRange = 60;

pWater = pDefault;
pWater.maxSlp = 0.001;
pWater.addNoise = 1;
pWater.NoiseExp = 1;
pWater.cv = .01;
pWater.alphMin = 0.01;
pWater.alphRange = 4;
pWater.valRange = 0;
pWater.movesRock = .2;

pBug = pDefault;

%% Set up Figure
fig = gcf;
fig.Color = [0 0 0];
ax = gca;
cla(ax)
ax.Box = 'on';
ax.NextPlot = "add";
axis(ax,'equal')

%% Set up sun
sun = light(ax);
sun.Color = [1 .7 .7];
moon = light(ax);
moon.Color = [.5 .5 .1];

if 1
    grass = rand(fSize).^4 * 1;
    rock = rand(fSize).^6 * 1000 + repmat([1:fSize]',[1 fSize])/fSize * 100; %density
    water = rand(fSize) + 1;

elseif 0
    load('.\rock.mat');
    load('.\grass.mat');
    water = rand(fSize) + 1;

else
    load('.\round1_rock.mat');
    load('.\round1_grass.mat');
    load('.\round1_water.mat');
end


pGrass.d = ones(fSize) * pGrass.maxSlp;
pRock.d = repmat(1:fSize,[fSize 1])/fSize * pRock.maxSlp + pRock.maxSlp; %density
%pRock.d = ones(fSize) * pRock.maxSlp;
pWater.d = ones(fSize) * pWater.maxSlp;

pGrass.s = surf(ax,grass);
pRock.s = surf(ax,rock);
pWater.s = surf(ax,water);

pGrass.s.CDataMapping = 'direct';
pGrass.s.CData = cat(3,grass*0,grass*0+rand(fSize),grass*0);
pGrass.s.FaceAlpha = .1;
pGrass.s.EdgeColor = 'none';
pGrass.s.FaceLighting = "gouraud";
pGrass.s.AmbientStrength = .9;
pGrass.s.SpecularStrength = 0;
pGrass.s.AlphaData = ones(fSize)*100;
pGrass.s.AlphaDataMapping = 'direct';
pGrass.s.FaceAlpha = 'flat';


pRock.s.CDataMapping = 'direct';
pRock.s.CData = cat(3,rand(fSize)*.1+.2,rand(fSize)*.1+.1,rand(fSize)*.1);
pRock.s.FaceAlpha = 1;
pRock.s.EdgeColor = 'none';
pRock.s.FaceLighting = "gouraud";
pRock.s.AmbientStrength = .9;
pRock.s.SpecularStrength = 0;
pRock.s.AlphaData = ones(fSize)*100;
pRock.s.AlphaDataMapping = "direct";
pRock.s.FaceAlpha = 'flat';


pWater.s.CDataMapping = 'direct';
pWater.s.CData = cat(3,rand(fSize)*.1+.1,rand(fSize)*.1+.1,rand(fSize)*.1+.6);
pWater.s.FaceAlpha = .3;
pWater.s.EdgeColor = 'none';
pWater.s.FaceLighting = "gouraud";
pWater.s.AmbientStrength = .2;
pWater.s.SpecularStrength = .8;
pWater.s.AlphaData = ones(fSize)*100;
pWater.s.AlphaDataMapping = "direct";
pWater.s.FaceAlpha = 'flat';


ax.Color = [0 0 .3];
ax.XLim = [1 fSize];
ax.YLim = [1 fSize];
ax.ZLim = [0 100];

%% Make bug
bx = round(fSize)/2;
bvx = 0;
by = round(fSize)/2;
bvy = 0;

targetWaterVolume = mean(water(:));
for r = 1: reps

    lightangle(sun,0,r*3/showStep);
    lightangle(moon,0,r*3/showStep+pi);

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
    water = water - (mean(water(:))-targetWaterVolume) * .1;
    if rand < 0.01
        water = water + rand(fSize).^2 * 10;
    end

    %%Change grass
    greenGrass = pGrass.s.CData(:,:,2);
    greenGrass = greenGrass + randn(fSize)*.1;
    greenGrass(greenGrass < 0.4) = .4;
    greenGrass(greenGrass > 0.6) = .6;
    pGrass.s.CData(:,:,2) = greenGrass;

    %%Gravity
    grass = shuField(grass,rock*0,pGrass);
    rock = shuField(rock,rock*0,pRock);
    [water rock] = shuField(water,rock,pWater);


    if mod(r,showStep)==0
        %%Render
        pGrass = surfField(grass-mean(grass)+2,rock,pGrass);
        pRock = surfField(rock,rock*0,pRock);
        pWater = surfField(water,rock,pWater);

        sum(water(:))
        drawnow
    end
end

end

function[field base] = shuField(rawField,base,p)

field = rawField + base;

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
move1a = (difField - p.d) * p.moveFrac * rand; %Shifted is bigger, give to unShifted
move1b = (-difField - p.d) * p.moveFrac * rand * -1; %Shifted is smaller, take from unshifted
move1a = min(move1a, circshift(rawField,1,1));
move1b = -min(-move1b, rawField);
move1a(move1a<0) = 0;
move1b(move1b>0) = 0;
move2a = circshift(move1a,-1,1) * -1; %Shifted is bigger, take from shifted
move2b = circshift(move1b,-1,1) * -1; %Shifted is smaller, give to shifted
field = field + move1a + move1b + move2a + move2b;

%%Move chuncks horizontal
sField = circshift(field,1,2);
difField = sField - field;
move1a = (difField - p.d) * p.moveFrac * rand;
move1b = (-difField - p.d) * p.moveFrac * rand * -1 ;
move1a = min(move1a, circshift(rawField,1,2));
move1b = -min(-move1b, rawField);
move1a(move1a<0) = 0;
move1b(move1b>0) = 0;
move2a = circshift(move1a,-1,2) * -1;
move2b = circshift(move1b,-1,2) * -1;
field = field + move1a + move1b + move2a + move2b;
field = field - base;

if p.movesRock %% Erosion
    base = base + (move1a + move1b + move2a + move2b) * p.movesRock;
end

end

function[p] = surfField(field,base,p)



if p.alphRange
    aField = (field - p.alphMin)/p.alphRange;
    p.s.AlphaData = aField * 100;
end
p.s.ZData = field+base;
%p.s.CData = field;
%p.s.EdgeColor = 'interp';
end
