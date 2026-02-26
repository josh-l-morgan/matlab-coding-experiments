
colormap gray(256)

%% Set vars
fsize = 100;
bnum = fsize ;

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
bc = (((1:bnum)'>(bnum/2))*2)-1;

%% Make field
esize = fsize+1;
eamp = 1;
ekern = ones(esize,esize);
[ey ex] = find(ekern);
dists = sqrt((ey -mean(ey)).^2 + (ex - mean(ex)).^2)+1;
ekern(:) = ones(length(dists),1)./(dists.^2);
ekern = ekern - ekern(fix(esize/2)+1,1);
ekern(ekern<0) = 0;
ekern = ekern * eamp/max(ekern(:));
image(ekern* 100)

cstamp = [1 1 1;1 1 1; 1 1 1];
[sy sx] = find(pstamp>=0);
sy = sy-2;
sx = sx-2;

self = ekern(sub2ind(size(ekern),fix(esize/2)+1+ sy,...
    fix(esize/2)+1+sx))';

%% Cathode
dsize = round(fsize/20);
nsize = fsize*2+1;
nkern = ones(nsize,nsize);
[ny nx] = find(nkern);
dists = sqrt((ny -mean(ny)).^2 + (nx - mean(nx)).^2)+1;
nkern(:) = ones(length(dists),1)./(dists.^2);
image(ekern* 1000)

cathode = field;
anode = field;
cathode(round(fsize/2),round(fsize/3)) = 0;
cathode = imfilter(cathode,fspecial('disk',dsize))>0;
anode(round(fsize/2),round(fsize-fsize/3)) = 0;
anode = imfilter(anode,fspecial('disk',dsize))>0;

wfield = wfield + cathode + anode;
nfield = fastCon(cathode-anode,nkern*.1 );


%% set up efield
wfield = uint8(repmat(wfield,[1 1 3]));    

c = 0; tic
while 1
    c = c +1;
    bind = sub2ind([fsize fsize],by,bx);
    bfield = bfield*0;
    bfield(bind) = bc;
    efield = fastCon(bfield,ekern); 
    efield = efield + nfield;
    %image((efield+1)*100),pause(.01)
   
    shifty = repmat(sy',length(by),1)+repmat(by,1,length(sy));
    shiftx = repmat(sx',length(bx),1)+repmat(bx,1,length(sx));

        samp = sub2ind([fsize fsize],shifty,shiftx);
        wals = wfield(samp);
        bals= bfield(samp);
        vals= efield(samp);
        vals = vals - repmat(self,size(vals,1),1) .* repmat(bc,1,size(vals,2));
        vals = vals .* repmat(bc,1,size(vals,2)) * -1;
        vals = vals - repmat(min(vals,[],2),1,size(vals,2));
        vals = vals + .0001;
        vals(wals>0)=0;
        vals(abs(bals)>0)=0;
        vals = vals./repmat(sum(vals,2),1,size(vals,2));
        vals = cumsum(vals,2);
        vals = vals - repmat(rand(size(vals,1),1),1,size(vals,2));
        vals = vals>0;
        vals = vals .* repmat(1:size(vals,2),size(vals,1),1);
        vals(vals==0) = size(vals,2)+1;
        targ = min(vals,[],2);
        targ(targ>size(vals,2))=(fix(size(vals,2)/2)+1);
        by = shifty(sub2ind(size(shifty),1:size(shifty,1),targ'))';
        bx = shiftx(sub2ind(size(shiftx),1:size(shiftx,1),targ'))';       
    
        
   if ~mod(c,1) 
       toc
    cfield(:,:,1) = (bfield >0)*255;
    cfield(:,:,2) = (bfield<0) * 255;
    efield(abs(bfield)>0) = -10000000000000;
    cfield(:,:,3) = efield * 500 +128;
    cfield = cfield + wfield*300;
    
    image(cfield),pause(.01)
    tic
   end
   %pause
end
