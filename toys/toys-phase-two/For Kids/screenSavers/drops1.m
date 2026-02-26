

cmap = hsv(100);

fsize = 200;
dropNum = 1000;
watFrac = .99;
maxSettle = 100;
grav = 1;

bigOnes = [1:dropNum] < (dropNum*(1-watFrac));


drops.m = ones(dropNum,1) * .1;
drops.m(bigOnes) = 1;
drops.x = rand(dropNum,1) * fsize;
drops.y = ones(dropNum,1) * fsize;
drops.y(bigOnes) = rand(sum(bigOnes),1)*fsize/5;
drops.vy = randn(dropNum,1) *0 ;
drops.vx = randn(dropNum,1) *0;
drops.col = rand(dropNum,1) * 100;
field = zeros(fsize,fsize);
reps = 10000;
bounceEfficacy = .9;

disksize = 3;
SE = strel('disk',disksize);

colormap(jet)
settle = 0;
for r = 1:reps
    drops.col(~bigOnes) = mod(drops.col(~bigOnes) + rand * 1000,100);
    drops.col(bigOnes) = mod(drops.col(bigOnes) + 1,100);
    drops.vy = drops.vy + grav;
    drops.vx = drops.vx + randn(dropNum,1) * .1;
    drops.vy = drops.vy + randn(dropNum,1) * .1;
        
    drops.y = drops.y + drops.vy;
    drops.x = drops.x + drops.vx;
    
    ref = drops.y>fsize;
    drops.y(ref) = fsize;
    drops.vy(ref) = drops.vy(ref) * -1 * bounceEfficacy;
    
    ref = drops.y<1;
    drops.y(ref) = 1;
    drops.vy(ref) = drops.vy(ref) *  -1 * bounceEfficacy;
    
    ref = drops.x>fsize;
    drops.x(ref) = fsize;
    drops.vx(ref) = drops.vx(ref) * -1 * bounceEfficacy;
    
    ref = drops.x<1;
    drops.x(ref) = 1;
    drops.vx(ref) = drops.vx(ref) *  -1 * bounceEfficacy;
    
    dropInd = sub2ind(size(field),round(drops.y),round(drops.x));
    colField  = zeros(fsize,fsize,3);
    for c = 1:3
        field = zeros(fsize,fsize);
        field(dropInd) = cmap(fix(drops.col)+1,c)*256;
        colField(:,:,c) = field;
    end
%     
%     vField = zeros(fsize);
%     for v = 1:dropNum
%        vField(dropInd(v)) =  vField(dropInd(v)) ...
%            + abs(drops.vx(v)) + abs(drops.vy(v));
%     end
%     % drops.x = drops.y + 1;
    
    
    uInd = unique(dropInd);
    hInd = histc(dropInd,uInd);
    hitInd = uInd(hInd>1);
    
    for h = 1:length(hitInd)
        atHit = dropInd==hitInd(h);
        numHit = sum(atHit);
        totV = sum(abs(drops.vx(atHit).* drops.m(atHit)) ...
            +abs(drops.vy(atHit).* drops.m(atHit)));
        meanV = totV/2/numHit * 1;
        drops.vy(atHit) = randn(numHit,1).* meanV./drops.m(atHit);
        drops.vx(atHit) = randn(numHit,1).* meanV./drops.m(atHit);

    end
    
    %colField = imfilter(colField,SE);
    image(uint8(colField)),pause(.1)
    
    if min(drops.y(bigOnes)) > (fsize/2)
        settle = settle + 1
    else
        settle = 0;
    end
    
    if settle > maxSettle
        settle = 0;
        drops.vy(bigOnes) = rand(sum(bigOnes),1)*-30;
                %drops.vx(bigOnes) = randn(sum(bigOnes),1)*30;

    end
    
    
end


