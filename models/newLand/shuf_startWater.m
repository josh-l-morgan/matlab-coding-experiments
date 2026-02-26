function[] = shuffleFields()

fSize = 300;
reps = 10000000;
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


pRock = pDefault;
pRock.maxSlp = 2;
pRock.cv = .5;

pGrass = pDefault;
pGrass.addNoise = 1;
pGrass.NoiseExp = 10;
pGrass.maxSlp = 5;
pGrass.valRange = 10;
pGrass.alphMin = 0;
pGrass.alphRange = 100;

pWater = pDefault;
pWater.maxSlp = 0.2;
pWater.addNoise = 0.1;
pWater.NoiseExp = 1;
pWater.cv = .1;
pWater.alphMin = 0.01;
pWater.alphRange = 4;
pWater.valRange = 0;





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

grass = rand(fSize).^4 * 1;
rock = rand(fSize).^6 * 1000;
water = rand(fSize) +10;


pGrass.d = ones(fSize);
pRock.d = repmat(1:fSize,[fSize 1])/fSize *2 + 1; %density
pWater.d = ones(fSize);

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

for r = 1: reps
    
    lightangle(sun,0,r*3);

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

    grass = shuField(grass,rock*0,pGrass);
    rock = shuField(rock,rock*0,pRock);
    water = shuField(water,rock,pWater);
    sum(water(:))

    pGrass = surfField(grass,rock,pGrass);
    pRock = surfField(rock,rock*0,pRock);
    pWater = surfField(water,rock,pWater);

    drawnow
end

end

function[field] = shuField(field,base,p)

canMove = field >= p.cv;
field = field + base;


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
scaleV = ((scaleV-1)/1000)+1;
field = (field-minV) * scaleV + minV;


%%Offset field
dif = minV - p.valMin;
field = field - dif/10;

end


%%Move chunks vertical
sField = circshift(field,1,1);
difField = sField - field;
difField = difField .* p.d;
% difField((difField<0) & ( ~canMove)) = 0;
% difField((difField>0) & (~circshift(canMove,1,1))) = 0;
move1 = ((difField > p.maxSlp) - (difField < -p.maxSlp)) * p.cv;
move2 = -1 * circshift(move1,-1,1)* p.cv;
field = field + move1 + move2;

%%Move chuncks horizontal
sField = circshift(field,1,2);
difField = sField - field;
difField = difField .* p.d;
% difField((difField<0) & ( ~canMove)) = 0;
% difField((difField>0) & (~circshift(canMove,1,2))) = 0;
move1 = ((difField > p.maxSlp) - (difField < -p.maxSlp)) * p.cv;
move2 = -1 * circshift(move1,-1,2)* p.cv;
field = field + move1 + move2;
field = field-base;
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
