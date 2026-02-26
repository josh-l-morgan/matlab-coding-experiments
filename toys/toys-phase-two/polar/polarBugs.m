
colormap gray(256)

%% Set vars
fsize = 100;
pnum = 10;
nnum = 10;

%% make fields
field = zeros(fsize,fsize);
pfield = field;
nfield = field;
wfield = field;
cfield = zeros(fsize,fsize,3,'uint8');
efield = field;

wfield(1,:) = 1; wfield(fsize,:) = 1;
wfield(:,1) = 1; wfield(:,fsize) = 1;

%% start bugs
px = fix(rand(pnum,1) * fsize-1) + 2;
py = fix(rand(pnum,1) * fsize-1) + 2;
ny = fix(rand(pnum,1) * fsize-1) + 2;
nx = fix(rand(pnum,1) * fsize-1) + 2;


%% Make stamps
pstamp = [1 1 1;1 0 1; 1 1 1];
[psy psx] = find(pstamp>=0);
nstamp = [1 1 1;1 0 1; 1 1 1];
[nsy nsx] = find(pstamp);

%% set up efield
    


reps = 1000;
for i = 1:reps
    
    pind = sub2ind([fsize fsize],py,px);
    nind = sub2ind([fsize fsize],ny,nx);
    pfield(pind) = 1;
    nfield(nind) = 1;
    pforce = fastCon(pfield,pstamp);
    nforce = fastCon(nfield,nstamp);
    efield = pforce-nforce;
    
    
    for n = 1:length(ny)
        shifty = nsy + ny(n);
        shiftx = nsx + nx(n);
        samp = sub2ind([fsize fsize],shifty,shiftx)
        vals= efield(samp);
        vals = vals -min(vals);
        vals = vals/sum(vals);
    end
    for p = 1:length(py)
    end
    
    
    
    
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

