%{
world consists of fields and things (things are too complicated
to be represented as fields). In general, every thing generates both an
exclusion field and a ID field.

% a type of thing is defined as a structure with a certain set of
information associated with it
%}
clear all


%% Variables
fsize = 150;
waterLevel = .03;
carbonDensity = 10000;
sunShine = 4;
delayTaprs = 2;

%%Moss Variables        Grass Variables
mv.eat.e = .1;          gv.eat.e = 1;
mv.eat.wet = .1;        gv.eat.wet = 1;
mv.eat.mist = .1;        gv.eat.mist = 0;
mv.eat.c = 1;           gv.eat.c = 1;
mv.spread.e = .1;       gv.spread.e = .1;
mv.spread.w = 1;        gv.spread.w = .1;
mv.spread.c = 1;        gv.spread.c = 4;
mv.cap.e = 10;          gv.cap.e = 10;
mv.cap.w = 10;          gv.cap.w = 10;
mv.cap.l = 5;           gv.cap.l = 5;
mv.spread.sporeSuccess = .1;    gv.spread.sporeSuccess = 1;
mv.surf = 1;            gv.surf = 1;
mv.deathrate = .01;     gv.deathrate = .001;
mv.spread.num = 1;      gv.spread.num = 1;

%%Lichen Variables    Cattails
lv.eat.e = .002;          cv.eat.e = .2;
lv.eat.wet = 0;         cv.eat.wet = 10;
lv.eat.mist = 1;        cv.eat.mist = 0;
lv.eat.c = 1;          cv.eat.c = 10;
lv.spread.e = .1;       cv.spread.e = .1;
lv.spread.w = 1;        cv.spread.w = 1;
lv.spread.c = .5;          cv.spread.c = 10;
lv.cap.e = 10;          cv.cap.e = 10;
lv.cap.w = 10;          cv.cap.w = 10;
lv.cap.l = 2;           cv.cap.l = 15;
lv.spread.sporeSuccess = .1;    cv.spread.sporeSuccess = .1;
lv.surf = 1;            cv.surf = 2;
lv.deathrate = .01;    cv.deathrate = .01;
lv.spread.num = 10;      cv.spread.num = 1000;

%% Tapr Variables
%%Rolly polies         Worms
atv.r.cap.food = 10;    atv.w.cap.food = 10;
atv.r.spread.c = 50;    atv.w.spread.c = 50;
atv.r.spread.e = 10;    atv.w.spread.e = 10;
atv.r.move.turn = .1;   atv.w.move.turn = .1;
atv.r.move.ecost = .5;  atv.w.move.ecost = .5;
atv.r.cap.e = 200;      atv.w.cap.e = 200;
atv.r.eat.mf = 1;       atv.w.eat.mf = 0;
atv.r.eat.gf = 0;       atv.w.eat.gf = 1;
atv.r.eat.lf = 0;       atv.w.eat.lf = 1;

%% Presets

colormap gray(256)
field = zeros(fsize, fsize);

%resources
mist = field;
wet = field;
sun = field + sunShine;
carbonfield = field+carbonDensity;
space = field + 1;

%plants
mf.e = field;
mf.w = field;
gf = mf;
cf = mf;
lf = mf;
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
    rdirt = conv2(rdirt,wkern,'same');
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
%wet(water>0) = 1000;
wkern = gaus3d([30 30 1],8);
mist = conv2(water, wkern,'same')*10;
mist = mist + .1;
mist(mist<0) = 0;

%% Surface
surface = dirt;

surface(walls>0) = 0;  %blocked
surface(walls==0) = 1; %dirt
surface(water>0) = 2; % water
allDirt = find(surface ==1);


mf.l = (rand(fsize,fsize)<.1) .* (surface == 1) ;
gf.l = (rand(fsize,fsize)<.1) .* (surface == 1);
lf.l = (rand(fsize,fsize)<.1) .* (surface == 1) ;
cf.l = (rand(fsize,fsize)<.1) .* (surface == 2);

apf.mf = mf;
apf.gf = gf;
apv.mv = mv;
apv.gv = gv;
apf.lf = lf;
apf.cf = cf;
apv.lv = lv;
apv.cv = cv;

    plantFields = fieldnames(apf);
    plantVariables = fieldnames(apv);

%% Color
dirtCol = [40 20 10];
waterCol = [10 20 60];
taprCol = [550 250 200];
grassCol = [30 70 15 ]/apv.gv.cap.l;
mossCol = [0 50 30]/apv.mv.cap.l;
lichCol = [10 30 40]/apv.lv.cap.l;
cattCol = [50 20 100]/apv.cv.cap.l;
wormCol = [100 200 100];
sunCol = [1.2 1.3 .5];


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
types = fieldnames(atv);
startNum = 10;
for tt = 1:length(types)
    for t = 1:startNum
        targ = fix(rand * length(y)) +1;
        atapr(t).y = y(targ);
        atapr(t).x = x(targ);
        atapr(t).lasttap = fix(rand*8)+1;
        atapr(t).food = 10;
        atapr(t).carbon = 10;
        atapr(t).energy = 100;
    end
    
    eval(['atf.' types{tt} '= atapr']);
end


ifield = zeros(fsize);



%% Make look field
tapy = [ -1 -1 -1  0  1  1  1  0];
tapx = [ -1  0  1  1  1  0 -1 -1];
yfield = repmat([1:fsize]',1,fsize);
yfield = yfield(:);
xfield = repmat([1:fsize],fsize,1);
xfield = xfield(:);

shiftx = repmat(xfield,[1 8])+repmat(tapx,[length(xfield) 1]);
shifty = repmat(yfield,[1 8]) + repmat(tapy,[length(yfield) 1]);
shiftx(shiftx<1) = 1;
shiftx(shiftx>fsize) = fsize;
shifty(shifty<1) = 1;
shifty(shifty>fsize) = fsize;

shifti = sub2ind(size(field),shifty,shiftx);


timePass = 0;
while 1
    timePass = timePass+1;
    shine = sin(timePass/240*(2*pi));
    shine(shine<-.5) = -.5;
    shine = shine + .5;
    remShine(timePass) = shine
    light = sun.*(1-wet)*shine;
    
    %carbonBalance = (sum(carbonfield(:))+sum(pf.l(:)))/allCarbon
    %meanEnergy = mean([tapr.energy])
    %meanWater = mean(pf.w(pf.l>0))
    pause(.01)
    
    %% grow vegitation
    for p = 1:length(plantFields)
        plant = plantFields{p};
        pf = getfield(apf,plantFields{p});
        pv = getfield(apv,plantVariables{p});
        
        %%get energy
        pf.e = pf.e + pf.l .* light * pv.eat.e;
        pf.e(pf.e > pv.cap.e) = pv.cap.e;
        
        %%get water
        pf.w = pf.w + pf.l .* mist * pv.eat.mist  + pf.l .* wet *pv.eat.wet;
        pf.w(pf.w> pv.cap.w) = pv.cap.w;
        
        %%who can grow?
        cangrow = (pf.l>0)  & (pf.e > pv.spread.e) & (pf.w > pv.spread.w);
        sumcangrow = sum(cangrow(:))
        getCarbon = max(min(carbonfield,1),0) .* pv.eat.c .* pf.l ./ pv.cap.l;
        
        
        %% if grow
        grow = (pf.l < pv.cap.l) & cangrow;
        grow = (grow .* (rand(fsize,fsize) < .5))>0;
        
        carbonfield(grow) = carbonfield(grow) - getCarbon(grow);
        
        pf.l(grow) = pf.l(grow) + getCarbon(grow);
        pf.e(grow) = pf.e(grow) - pv.spread.e;
        pf.w(grow) = pf.w(grow) - pv.spread.w;
        
        
        %% if spread
        spread = (pf.l>=pv.cap.l) & cangrow ;
        if sum(spread(:))
            if (strcmp(plant,'mf') | strcmp(plant,'lf'))
                %% spread pf.l
                
                [mossy mossx] = find(spread);
                usem = find(rand(length(mossy),1)< 1);
                sourceInd = sub2ind(size(field),mossy(usem),mossx(usem));
                useInd = sub2ind(size(field),mossy(usem),mossx(usem));
                getlook = sub2ind(size(shifti),repmat(sourceInd,[1,8]),...
                    repmat(1:8,[length(sourceInd) 1]));
                tapi = shifti(getlook)';
                
                tapsurf = surface(tapi);
                ok = (tapsurf == 1) & space(tapi);
                [sok sord] = sort(ok,'descend');
                sumreal = sum(ok,1);
                sumok = sumreal;
                sumok(sumok<1) = 1;
                pickOK = fix(rand(size(sumok)).*sumok)+1;
                sordInd = sub2ind(size(sord),pickOK,1:size(sord,2));
                dtarg = sord(sordInd);
                targi = sub2ind(size(tapi),dtarg,1:size(tapi,2));
                targ = tapi(targi);
                targ = targ(sumreal>0);
                
                pf.l(targ) = pf.l(targ) + 1
                useInd = sourceInd(sumreal>0);
                pf.l(useInd) =  pf.l(useInd) -1;
                pf.e(useInd) =  pf.e(useInd) -pv.spread.e;
                space(useInd) = 0;
                
                %% switch to spore
                repro = sourceInd(sumreal==0);
                pf.e(repro) = pf.e(repro) - pv.spread.e ;
                pf.l(repro) = pf.l(repro)-1;
                
                sporeID = randperm(find(surface>0),length(repro)); %landing site
                
                landing = find((rand(length(repro),1) < pv.spread.sporeSuccess) & (space(sporeID)))
                pf.l(sporeID(landing)) = pf.l(sporeID(landing)) + .5;
                carbonfield(sporeID(landing)) = carbonfield(sporeID(landing)) + .5;
                space(sporeID(landing)) = 0;
                
                carbonfield(sporeID(~landing)) = carbonfield(sporeID(~landing)) + 1;
                
                
            elseif strcmp(plant,'gf') | strcmp(plant,'cf')  %%spread grass
                
                pf.l(spread) = 0;
                seedIDs = randperm(find(surface>0),pv.spread.num * sum(spread(:)));
                seeds(seedIDs) = 1;
                carbonfield(spread) = carbonfield(spread) + pf.l(spread) - (pf.l(spread)>0 * pv.spread.c);
                cperSeed = pv.spread.c/pv.spread.num;
                carbonfield = carbonfield + seeds .* ((~space + ~(surface == pv.surf))>0)*cperSeed; %dead seeds
                pf.l = pf.l + seeds .* space .* (surface == pv.surf)*cperSeed;
                seeds = seeds * 0;
            end % if what kind of plant
        end%if spread
        
        
        % prune pf.l
        [grassy grassx] = find(pf.l);
        killm = rand(length(grassy),1)< pv.deathrate;
        killind = sub2ind(size(pf.l),grassy(killm),grassx(killm));
        reduction = min(1,pf.l(killind));
        pf.l(killind) = pf.l(killind)-reduction;
        carbonfield(killind) = carbonfield(killind) + reduction;
        
        
        %             setfield(apf,plantFields{p},pf);
        %             setfield(apv,plantVariables{p},pv);
        %assignin('base',['apf.' plantFields{p}],pf)
        eval(['apf.' plantFields{p} '= pf']);
        eval(['apv.' plantVariables{p} '= pv']);
        
    end  %run all plants
    space = (apf.mf.l <= 0) & (apf.gf.l <= 0);
    
    %% run tapr
    if timePass > delayTaprs
        
        
        
        
        taprFields = fieldnames(atf);
        taprVariables = fieldnames(atv);
          ifield = ifield * .2;
            wfield = wfield * .9;
        for p = 1:length(taprFields)
            tapper = taprFields{p};
            tapr = getfield(atf,taprFields{p});
            tv = getfield(atv,taprVariables{p});
            
            allX = [tapr.x]';
            allY = [tapr.y]';
            sourceInd = sub2ind(size(field),allY,allX);
            getlook = sub2ind(size(shifti),repmat(sourceInd,[1,8]),...
                repmat(1:8,[length(sourceInd) 1]));
            atapi = shifti(getlook)';
            
            %% Preference field 
            pref = apf.mf.l * tv.eat.mf + ...
                apf.gf.l * tv.eat.gf + ...
                apf.lf.l * tv.eat.lf;
            for m = 1: length(tapr)
                if tapr(m).energy > 0
                    mossHere = pref(tapr(m).y,tapr(m).x)>.1;
                    
                    if (tapr(m).carbon > tv.spread.c) & (tapr(m).energy > tv.spread.e);
                        tapr(m).energy = tapr(m).energy - tv.spread.e/3;
                        tapr(m).energy = tapr(m).energy/2;
                        newID = length(tapr)+1
                        tapr(m).carbon = tapr(m).carbon/2;
                        tapr(newID) = tapr(m);
                        
                    elseif tapr(m).food > tv.cap.food
                        tapr(m).food = tapr(m).food - tv.cap.food;
                        carbonfield(tapr(m).y,tapr(m).x) = ...
                            carbonfield(tapr(m).y,tapr(m).x) +tv.cap.food/2;
                        tapr(m).carbon = tapr(m).carbon + tv.cap.food/2;
                    elseif mossHere>0 %eat 
                        for ef = 1: length(plantFields)
                            pf = getfield(apf,plantFields{p});
                            plantHere = pf.l(tapr(m).y,tapr(m).x);
                            if plantHere>0  
                                eat = min(plantHere,1);
                                eatEnergy = eat/plantHere * pf.e(tapr(m).y,tapr(m).x);
                                tapr(m).energy =min(tv.cap.e, tapr(m).energy + eatEnergy * .1);
                                pf.l(tapr(m).y,tapr(m).x)= pf.l(tapr(m).y,tapr(m).x)-eat;
                                pf.e(tapr(m).y,tapr(m).x)= pf.e(tapr(m).y,tapr(m).x)-eat;
                                eval(['apf.' plantFields{p} '= pf']);

                            end

                            
                        end
                        
                        
                        
                        
                        eat = min(mossHere,1);
                        eatEnergy = eat/mossHere * apf.mf.e(tapr(m).y,tapr(m).x);
                        apf.mf.e(tapr(m).y,tapr(m).x) =  apf.mf.e(tapr(m).y,tapr(m).x) - eatEnergy;
                        apf.mf.l(tapr(m).y,tapr(m).x) = mossHere - eat;
                        tapr(m).food = tapr(m).food + eat;
                        
                        
                        
                        
                        
                    else
                        tapi = atapi(:,m);
                        tapsurf = surface(tapi);
                        ok = find(tapsurf == 1);
                        
                        if length(ok)>0
                            tapmoss = apf.mf.l(tapi)+rand(length(tapi),1);
                            maxMoss = max(tapmoss);
                            if maxMoss<1
                                mtarg = tapr(m).lasttap;
                                if ~ismember(ok,mtarg)
                                    mtarg = ok(fix(rand*length(ok))+1);
                                end
                            else %found apf.mf.l
                                mtarg = find(tapmoss == maxMoss,1);
                            end %apf.mf.l or not
                            [targy targx] = ind2sub(size(field),tapi(mtarg));
                            tapr(m).y = targy;
                            tapr(m).x = targx;
                            tapr(m).lasttap = mtarg;
                            tapr(m).energy = tapr(m).energy - tv.move.ecost;
                        end %% if there is a place to move
                        
                        
                    end % if eating or not
                    
                    %% paint fields
                    if strcmp(tapper,'w')
                        wfield(tapr(m).y,tapr(m).x) = 1;
                    elseif strcmp(tapper,'r')
                        ifield(tapr(m).y,tapr(m).x) = 1;
                    end
                    
                    if rand < tv.move.turn
                        tapr(m).lasttap = mod(tapr(m).lasttap + round(rand)*2-2,8)+1 ;
                    end
                else %if it has no energy
                    carbonfield(tapr(m).y,tapr(m).x) =  carbonfield(tapr(m).y,tapr(m).x) + ...
                        tapr(m).carbon + tapr(m).food;
                    tapr(m).carbon  = 0;
                    tapr(m).food = 0;
                    
                end
            end % run all taprods
            eval(['atf.' taprFields{p} '= tapr']);
            
        end  %run all plants
    end % wait for timePass before running taprs
    
    
    %% display
    showcolor = uint8(color);
    for c = 1:3
        tempcol = color(:,:,c);
        tempcol = tempcol + apf.mf.l * mossCol(c);
        tempcol = tempcol + apf.gf.l * grassCol(c);
        tempcol = tempcol + apf.lf.l * lichCol(c);
        tempcol = tempcol + apf.cf.l * cattCol(c);
        tempcol = tempcol*.3 + tempcol*.7 .* light/sunShine*sunCol(c);
        tempcol(wfield>.5) = wfield(wfield>.5) * wormCol(c);
        tempcol(ifield>.01) = ifield(ifield>.01) * taprCol(c);
        
        showcolor(:,:,c) = tempcol;
    end
    %subplot(1,1,1)
    image(uint8(showcolor(15:end-15,15:end-15,:)))
    %subplot(1,2,2)
    %image(carbonfield)
    %image(apf.mf.l * 1000)
    pause(.1)
    
    
    
end



