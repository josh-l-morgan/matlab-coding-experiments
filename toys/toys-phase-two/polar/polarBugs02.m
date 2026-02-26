
colormap gray(256)

%% Set vars
fsize = 100;
bnum = 100;

%% make fields
field = zeros(fsize,fsize);
bfield = field;
wfield = field;
cfield = zeros(fsize,fsize,3,'uint8');
efield = field;

wfield(1,:) = 1; wfield(fsize,:) = 1;
wfield(:,1) = 1; wfield(:,fsize) = 1;

%% start bugs
bx = fix(rand(bnum,1) * (fsize-4)) + 2;
by = fix(rand(bnum,1) * (fsize-4)) + 2;
bc = fix(rand(bnum,1) *2)*2 - 1;

%% Make stamps
cstamp = [1 1 1;1 1 1; 1 1 1];
[sy sx] = find(pstamp>=0);
sy = sy-2;
sx = sx-2;

%% set up efield
    


reps = 1000;
for i = 1:reps
    
    bind = sub2ind([fsize fsize],by,bx);
    bfield = bfield*0;
    bfield(bind) = bc;
    efield = fastCon(bfield,cstamp);
    %image((efield+1)*100),pause(.01)
    for b = 1:bnum
        shifty = sy + by(b);
        shiftx = sx + bx(b);
        samp = sub2ind([fsize fsize],shifty,shiftx);
        wals = wfield(samp)
        vals= efield(samp);
        vals = vals * bc(b) * -1;
        vals = vals -min(vals);
        vals = vals + .01;
        vals(wals>0)=0;
        vals = vals/sum(vals);
        vals = cumsum(vals);
        vals = vals-rand;
        targ = min(find(vals>0));
        by(b) = shifty(targ);
        bx(b) = shiftx(targ);       
    end   
    
    cfield(:,:,1) = (bfield >0)*255;
    cfield(:,:,2) = (bfield<0) * 255;
    cfield(:,:,3) = (efield + 1) * 50 +128;
    image(cfield),pause(.01)
    
end

%% display
pind = sub2ind([fsize fsize],py,px);
nind = sub2ind([fsize fsize],ny,nx);
pfield(pind) = 1;
nfield(nind) = 1;

cfield(:,:,1) = wfield * 255 + pfield * 255;
cfield(:,:,2) = wfield * 255 + nfield  * 255;
cfield(:,:,3) = wfield * 255;

image(cfield)

