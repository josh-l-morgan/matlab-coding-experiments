%{
world consists of fields and things (things are too complicated
to be represented as fields). In general, every thing generates both an
exclusion field and a ID field.

% a type of thing is defined as a structure with a certain set of
information associated with it
%}
colormap gray(256)
clear all
fsize = 200;
field = zeros(fsize, fsize);
ifield = field;
wfield = field;
carbonfield = field+100;

%% dirt
dirt = zeros(fsize,fsize)+.5;
ksize = [11 10 10  10 3];
mid = [round(fsize/2-fsize/3) round(fsize/2+fsize/3)];
for w = 1:length(ksize)
    rdirt = rand(fsize,fsize);
    wkern = gaus3d([50 50 1],ksize(w));
    rdirt = fastCon(rdirt,wkern);
    sampDirt = rdirt(mid(1):mid(2),mid(1):mid(2));
    
    rdirt = rdirt/std(sampDirt(:));
    dirt = dirt+rdirt/length(ksize);
    
    %image(dirt*5),pause(.1)
end
range = dirt(mid(1):mid(2),mid(1):mid(2));

stdevR = std(range(:));
meanR = mean(range(:));
dirt = 100 - (dirt-meanR)  *20/stdevR;
range = dirt(mid(1):mid(2),mid(1):mid(2));

stdevR = std(range(:));
meanR = mean(range(:));

image(dirt),pause(.01)


%% water
waterLevel = .03;
sortDirt  = sort(dirt(:),'ascend');
water = dirt;
water = water <= sortDirt(round(length(sortDirt) * waterLevel));
walls = dirt >= sortDirt(round(length(sortDirt) * .9));
image(water*1000)

wet = 50-((dirt-meanR)/stdevR)*100;
wkern = gaus3d([20 20 1],3);
spray = fastCon(water, wkern)*100;
wet = wet + spray;
image(wet)


%% Surface
surface = dirt;

surface(walls>0) = 0;  %blocked
surface(walls==0) = 1; %dirt
surface(water>0) = 2; % water

image(surface*200)

%% moss
maxMoss = 3;
moss = (rand(fsize,fsize)<.01) .* (surface == 1);


%% Color
dirtCol = [.4 .2 .1];
waterCol = [.1 .2 .9];
isopCol = [150 150 150];
mossCol = [1 10 3 ];
wormCol = [150 100 150];
testCol(1,1,:) = waterCol
image(uint8(testCol*200))

dD = dirt*.7+70;
color = cat(3,dD*dirtCol(1), dD*dirtCol(2),dD*dirtCol(3));

for c = 1:3
    temp = color(:,:,c);
    temp(water) = temp(water) + waterCol(c)*50;
    temp(walls) = temp(walls)/dirtCol(c)/5;
    color(:,:,c) = temp;
end

image(uint8(color))
%% make worms

[y x] = find(surface==2);
for w = 1:10
    targ = fix(rand * length(y))+1;
    worms(w).x = y(targ);
    worms(w).y = x(targ);
    worms(w).m = 0; %No Moss
end

wfield = zeros(fsize);

%% make isop

[y x] = find(surface==2);
for m = 1:10
    targ = fix(rand * length(y))+1;
    isop(m).x = y(targ);
    isop(m).y = x(targ);
    isop(m).m = 0; %no moss
end

ifield = zeros(fsize);



%%
tapy = [ -1 -1 -1 0 0 0 1 1 1];
tapx = [ -1 0 1 -1 0 1 -1 0 1];

for r = 1 : 1000
    
    
    %% moss growth
    threshfield = ones(fsize)*100;
    
    cangrow = (moss>0) & (moss<maxMoss);
    growthPot = min(cat(3,carbonfield,threshfield,wet),[],3);
    grow = (growthPot/100>rand(fsize)) & cangrow;
    moss(grow) = moss(grow)+1;
    carbonfield(grow) = carbonfield(grow)-1;
    
    [mossy mossx] = find(moss);
    mrand = rand(length(mossy),1);
    [sortmoss permoss] = sort(mrand);
    changeMoss = round(length(permoss)/100)+1;
    usem = permoss(1:changeMoss);
    killm = permoss(end-changeMoss+1:end);
    killind = sub2ind(size(moss),mossy(killm),mossx(killm));
    moss(killind) = moss(killind)-1;
    
    for m = 1:length(usem)
        feely = round(tapy + mossy(usem(m)));
        feelx = round(tapx + mossx(usem(m)));
        tapi = sub2ind(size(dirt),feely,feelx);
        tapsurf = surface(tapi);
        ok = find(tapsurf == 1);
        
        if length(ok)>0
            dtarg = ok(fix(rand*length(ok))+1);
            moss(feely(dtarg), feelx(dtarg)) = moss(feely(dtarg), feelx(dtarg))+1;
        end
    end
    
    moss(moss>maxMoss) == maxMoss;
    
    
    ifield = ifield * .2;
    for m = 1: length(isop)
        mossHere = moss(isop(m).y,isop(m).x);
        if mossHere>0 %eat
            eat = min(mossHere,1);
            moss(isop(m).y,isop(m).x) = mossHere - eat;
            isop(m).m = isop(m).m + eat;
        else
            
            
            feely = round(tapy + isop(m).y);
            feelx = round(tapx + isop(m).x);
            tapi = sub2ind(size(dirt),feely,feelx);
            tapsurf = surface(tapi);
            ok = find(tapsurf == 1);
            
            if length(ok)>0
                tapmoss = moss(tapi)+rand(1,length(tapi));
                mtarg = find(tapmoss == max(tapmoss),1);
                %dtarg = ok(fix(rand*length(ok))+1);
                isop(m).y = feely(mtarg);
                isop(m).x = feelx(mtarg);
            end
            
            
        end
        ifield(isop(m).y,worms(m).x) = 1;
        %image(wfield*1000),pause(.1)
    end
    wfield = wfield * .9;
    
    for w = 1:length(worms)
        mossHere = moss(worms(m).y,worms(m).x);
        if mossHere>0 %eat
            eat = min(mossHere,1);
            moss(worms(m).y,worms(m).x) = mossHere - eat;
            worms(m).m = worms(m).m + eat;
        else
            
            feely = round(tapy + worms(w).y);
            feelx = round(tapx + worms(w).x);
            tapi = sub2ind(size(dirt),feely,feelx);
            tapsurf = surface(tapi);
            ok = find(tapsurf == 1);
            
            if length(ok)>0
                tapmoss = moss(tapi)+rand(1,length(tapi));
                mtarg = find(tapmoss == max(tapmoss),1);
                %dtarg = ok(fix(rand*length(ok))+1);
                worms(w).y = feely(mtarg);
                worms(w).x = feelx(mtarg);
            end
        end
        wfield(worms(w).y,worms(w).x) = 1;
        %image(wfield*1000),pause(.1)
    end
    
    showcolor = color;
    for c = 1:3%* wormCol(c);
        tempcol = color(:,:,c);
        tempcol = tempcol + moss * mossCol(c);
        tempcol(wfield>.5) = wfield(wfield>.5) * wormCol(c);
        tempcol(ifield>.01) = ifield(ifield>.01) * isopCol(c);
        showcolor(:,:,c) = tempcol;
    end
    image(uint8(showcolor)),pause(.1)
    
    
    
end



