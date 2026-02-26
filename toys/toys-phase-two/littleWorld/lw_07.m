%{
world consists of fields and things (things are too complicated
to be represented as fields). In general, every thing generates both an
exclusion field and a ID field.

% a type of thing is defined as a structure with a certain set of
information associated with it
%}
clear all


%% Variables
waterLevel = .03;
carbonDensity = 10;

%%Moss Variables
mv.eat.e = 1;
mw.eat.wet = 1;
mv.eat.mist = 1;
mv.eat.c = 1;
mv.spread.e = 1; %mf.l energy to invade adjacent pixel
mv.spread.w = 1;
mv.cap.e = 100;
mv.cap.w = 100;
mv.cap.l = 5;
mv.spread.sporeSuccess = .1;

%%Grass Variables
gv.eat.e = .3;
gv.eat.wet = 1;
gv.eat.mist = 1;
gv.eat.c = 1;
gv.cap.e = 100;
gv.cap.w = 10;
gv.cap.l = 15;
seedNum = 5;
grassMassTransfer = .1;
gv.spread.e = 10;
gv.spread.w = 10;

%%Tapr Variables
tv.cap.food = 10; %taprs are full
tv.spread.c = 100;
tv.spread.e = 100;
tv.move.turn = .1;
tv.move.ecost = 1; %tapr energy to move to new pixel
tv.cap.e = 200;


%% Presets

colormap gray(256)
fsize = 150;
field = zeros(fsize, fsize);

%resources
mist = field;
wet = field;
sun = field + 1;
carbonfield = field+carbonDensity;

%plants
mf.e = field;
mf.w = field;
gf.e = field;
gf.w = field;
seeds = field;

allCarbon = sum(carbonfield(:));

%display fields
ifield = field;
wfield = field;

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
dirt = max(dirt(:))-dirt;
range = dirt(mid(1):mid(2),mid(1):mid(2));
dirt = dirt/max(range(:));

%% water
sortDirt  = sort(dirt(:),'ascend');
water = dirt;
water = water <= sortDirt(round(length(sortDirt) * waterLevel));
walls = dirt >= sortDirt(round(length(sortDirt) * .9));
%image(water*1000)

wet = 1 - dirt;
wet(wet<0) = 0;
wet(wet>1) = 1;
wkern = gaus3d([30 30 1],8);
mist = fastCon(water, wkern)*10;
mist(mist<0) = 0;
 
%% Surface
surface = dirt;

surface(walls>0) = 0;  %blocked
surface(walls==0) = 1; %dirt
surface(water>0) = 2; % water
allDirt = find(surface ==1);

%% seed vegitation
mf.l = (rand(fsize,fsize)<.01) .* (surface == 1);
gf.l = (rand(fsize,fsize)<.01) .* (surface == 1);

%% Color
dirtCol = [40 20 10];
waterCol = [10 20 60];
taprCol = [150 150 150];
mossCol = [1 20 5 ];
grassCol = [6 8 2];
wormCol = [150 100 150];


dD = dirt+.3;
color = cat(3,dD*dirtCol(1), dD*dirtCol(2),dD*dirtCol(3));

for c = 1:3
    temp = color(:,:,c);
    temp(water) = temp(water) + waterCol(c);
    temp(walls) = temp(walls)/dirtCol(c);
    color(:,:,c) = temp;
end

%% make tapr

[y x] = find(surface==1);
types = {'worm','isop'};
for m = 1:20
    targ = fix(rand * length(y))+1;
    tapr(m).x = y(targ);
    tapr(m).y = x(targ);
    tapr(m).lasttap = fix(rand*8)+1;
    tapr(m).mf.l = 10; %no mf.l
    tapr(m).type = pick(types);
    tapr(m).carbon = tv.cap.food;
    tapr(m).energy = 100;
end

ifield = zeros(fsize);



%%
tapy = [ -1 -1 -1  0  1  1  1  0];
tapx = [ -1  0  1  1  1  0 -1 -1];

while 1
    
    light = (sun+dirt)/2;
    carbonBalance = (sum(carbonfield(:))+sum(mf.l(:)))/allCarbon
    meanEnergy = mean([tapr.energy])
    meanWater = mean(mf.w(mf.l>0))
    pause(.01)
    
    %% grow vegitation
    %%get energy
    mf.e = mf.e + mf.l * light * mv.eat.e;
    mf.e(mf.e > mv.cap.e) = mv.cap.e;
    
    %%get water
    mf.w = mf.w + mf.l * mist + mf.l * wet;
    mf.w(mf.w> mv.cap.w) = mv.cap.w;
    
    %%who can grow?
    cangrow = (mf.l>0)  & (mf.e > mv.spread.e) & (mf.w > mv.spread.w);
    getCarbon = max(min(carbonfield,1),0) .* mv.eat.c .* mf.l ./ mv.cap.l;
    
    
    %% if grow
    grow = (mf.l < mv.cap.l) & cangrow;
    %grow =grow(rand(length(grow),1)< .5);

    carbonfield(grow) = carbonfield(grow) - getCarbon(grow);
    
     maxgrown = max(mf.l(grow))
    if maxgrown > mv.cap.l 
        pause
    end
    
    mf.l(grow) = mf.l(grow) + getCarbon(grow);
    mf.e(grow) = mf.e(grow) - mv.spread.e;
    mf.w(grow) = mf.w(grow) - mv.spread.w;   
    
   
    
    %% if spread
    spread = (mf.l>=mv.cap.l) & cangrow ;
    sumSpread = sum(spread(:))
    
    %% spread mf.l
    [mossy mossx] = find(spread);
    usem = find(rand(length(mossy),1)< 1);
    
    for m = 1:length(usem)
        feely = round(tapy + mossy(usem(m)));
        feelx = round(tapx + mossx(usem(m)));
        tapi = sub2ind(size(dirt),feely,feelx);
        tapsurf = surface(tapi);
        tapmoss = mf.l(tapi);
        ok = find((tapsurf == 1) & ( tapmoss <= 0 ));
        
        if (length(ok)>0)
            
            dtarg = tapi(ok(fix(rand*length(ok))+1));
            targetMoss = mf.l(dtarg);
                mf.l(dtarg) = mf.l(dtarg)+1;
                mf.l(mossy(usem(m)),mossx(usem(m))) = mf.l(mossy(usem(m)),mossx(usem(m)))-1;
                mf.e(mossy(usem(m)),mossx(usem(m))) = mf.e(mossy(usem(m)),mossx(usem(m))) - mv.spread.e;
           
        else%release spore
            mf.e(mossy(usem(m)),mossx(usem(m))) = mf.e(mossy(usem(m)),mossx(usem(m))) - mv.spread.e ;
            mf.l(mossy(usem(m)),mossx(usem(m))) = mf.l(mossy(usem(m)),mossx(usem(m)))-1;
            
            sporeID = pick(allDirt); %landing site
            if (rand < mv.spread.sporeSuccess) & (mf.l(sporeID) ==0)
                mf.l(sporeID) = mf.l(sporeID) + .5;
                carbonfield(sporeID) = carbonfield(sporeID) + .5;
                
            else
                carbonfield(sporeID) = carbonfield(sporeID) + 1;
            end
        end
    end
    
     % prune mf.l
    [grassy grassx] = find(mf.l >(gv.cap.l - 1));
    killm = rand(length(grassy),1)< .1;
    killind = sub2ind(size(mf.l),grassy(killm),grassx(killm));
    reduction = min(1,mf.l(killind));
    mf.l(killind) = mf.l(killind)-reduction;
    carbonfield(killind) = carbonfield(killind) + reduction;
   
    
    %% grow gf.l
    gf.e = gf.e + gf.l *light* gv.eat.e;
    gf.e(gf.e > gv.cap.e) = gv.cap.e;
   
    gf.w = gf.w + gf.l * wet + gf.l * mist;
    gf.w(gf.w> gv.cap.w) = gv.cap.w;
    
    %% if grow
    grow = (gf.l < gv.cap.l) & cangrow;
    getCarbon = min(carbonfield,1) .* gv.eat.c .* gf.l ./ gv.cap.l;
    carbonfield(grow) = carbonfield(grow) - getCarbon(grow);
    gf.l(grow) = gf.l(grow) + getCarbon(grow);
    gf.e(grow) = gf.e(grow) - mv.spread.e;
    gf.w(grow) = gf.w(grow) - mv.spread.w;    
    
    %% if spread
    spread = (gf.l>=gv.cap.l) & cangrow;
    gKern = gaus3d([60 60 1],10);
    
    canSpread = (gf.l >(gv.cap.l - 1)) & (gf.e > gv.spread.e);
    [grassy grassx] = find(canSpread);
    useg = find(rand(length(grassy),1)< .1);
    for g = 1: length(useg);
        y = grassy(useg(g));
        x = grassx(useg(g));
        carbonfield(y,x) = carbonfield(y,x)+ gf.l(y,x) - seedNum;
        gf.l(y,x) = 0;
        seedIDs = pick(allDirt,seedNum);
        seeds(seedIDs) = seeds(seedIDs) +1;
    end
    carbonfield = carbonfield + seeds .* (mf.l > 0);
    gf.l = gf.l + seeds .* (mf.l <= 0);
    seeds = seeds * 0;
    

    
    %% prune gf.l
    [grassy grassx] = find(gf.l >(gv.cap.l - 1));
    killm = rand(length(grassy),1)< .1;
    killind = sub2ind(size(gf.l),grassy(killm),grassx(killm));
    reduction = min(1,gf.l(killind));
    gf.l(killind) = gf.l(killind)-reduction;
    carbonfield(killind) = carbonfield(killind) + reduction;
   
    
    %% run tapr
    ifield = ifield * .2;
    
    wfield = wfield * .9;
    for m = 1: length(tapr)
        if tapr(m).energy > 0
            mossHere = mf.l(tapr(m).y,tapr(m).x);
            if (tapr(m).carbon > tv.spread.c) & (tapr(m).energy > tv.spread.e);
                tapr(m).energy = tapr(m).energy - tv.spread.e/3;
                tapr(m).energy = tapr(m).energy/2;
                newID = length(tapr)+1
                tapr(m).carbon = tapr(m).carbon/2;
                tapr(newID) = tapr(m);
                
            elseif tapr(m).mf.l > tv.cap.food
                tapr(m).mf.l = tapr(m).mf.l - tv.cap.food;
                carbonfield(tapr(m).y,tapr(m).x) = ...
                    carbonfield(tapr(m).y,tapr(m).x) +tv.cap.food/2;
                tapr(m).carbon = tapr(m).carbon + tv.cap.food/2;
            elseif mossHere>0 %eat
                eat = min(mossHere,1);
                eatEnergy = eat/mossHere * mf.e(tapr(m).y,tapr(m).x);
                tapr(m).energy =min(tv.cap.e, tapr(m).energy + eatEnergy * .1);
                mf.e(tapr(m).y,tapr(m).x) =  mf.e(tapr(m).y,tapr(m).x) - eatEnergy;
                mf.l(tapr(m).y,tapr(m).x) = mossHere - eat;
                tapr(m).mf.l = tapr(m).mf.l + eat;
            else
                feely = round(tapy + tapr(m).y);
                feelx = round(tapx + tapr(m).x);
                tapi = sub2ind(size(dirt),feely,feelx);
                tapsurf = surface(tapi);
                ok = find(tapsurf == 1);
                
                if length(ok)>0
                    tapmoss = mf.l(tapi)+rand(1,length(tapi));
                    maxMoss = max(tapmoss);
                    if maxMoss<1
                        mtarg = tapr(m).lasttap;
                        if ~ismember(ok,mtarg)
                            mtarg = ok(fix(rand*length(ok))+1);
                        end
                    else %found mf.l
                        mtarg = find(tapmoss == maxMoss,1);
                    end %mf.l or not
                    tapr(m).y = feely(mtarg);
                    tapr(m).x = feelx(mtarg);
                    tapr(m).lasttap = mtarg;
                    tapr(m).energy = tapr(m).energy - tv.move.ecost;
                end %% if there is a place to move
                
                
            end % if eating or not
            
            %% paint fields
            if strcmp(tapr(m).type,'worm')
                wfield(tapr(m).y,tapr(m).x) = 1;
            elseif strcmp(tapr(m).type,'isop')
                ifield(tapr(m).y,tapr(m).x) = 1;
            end
            
            if rand < tv.move.turn
                tapr(m).lasttap = mod(tapr(m).lasttap + round(rand)*2-2,8)+1 ;
            end
        else %if it has no energy
            carbonfield(tapr(m).y,tapr(m).x) =  carbonfield(tapr(m).y,tapr(m).x) + ...
                tapr(m).carbon + tapr(m).mf.l;
            tapr(m).carbon  = 0;
            tapr(m).mf.l = 0;
            
        end
    end % run all taprods
    
    
    
    %% display
    showcolor = uint8(color);
    for c = 1:3
        tempcol = color(:,:,c);
        tempcol = tempcol + mf.l * mossCol(c);
        tempcol = tempcol + gf.l * grassCol(c);
        tempcol(wfield>.5) = wfield(wfield>.5) * wormCol(c);
        tempcol(ifield>.01) = ifield(ifield>.01) * taprCol(c);
        showcolor(:,:,c) = tempcol;
    end
    image(uint8(showcolor(15:end-15,15:end-15,:)))
    pause(.1)
    
    
    
end



