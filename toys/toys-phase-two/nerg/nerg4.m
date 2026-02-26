colormap gray(255)
clear all
while 1
    fsize = 100;
    N = 10;
    avoidOther = 4; %relative repulsion from other
    largefox = rand(fsize*3);
    gkern = gaus3d([10,10,1],3);
    largefox = fastCon(largefox,gkern);
    fox = largefox(fsize+1:fsize*2,fsize+1:fsize*2);

    fox = rand(fsize);
    fox = 1-fastCon(fox,gkern);
    fox = fox - min(fox(:));
    fox = fox / max(fox(:));
    troph = fox;


    siz = size(fox);
    ring = zeros(fsize);
    past = ring;
    fill = ring;
    
    
    ring(:,1) = 1;
    ring(:,fsize) = 1;
    ring(1,:) = 1;
    ring(fsize,:) = 1;
    fox = fox + ring*10000;

    image(fox*255)

    for i = 1:N
        A(i).x = fix(rand*(fsize-2))+2;
        A(i).y = fix(rand*(fsize-2))+2;
        cola = [rand rand rand];
        cola = cola - min(cola);
        cola = cola/max(cola);
        colA(i,:) = cola;
        Past(:,:,i) = past;
    end

    land = uint8(cat(3,fox,fox,fox)* 100);
    image(land)


    ly = [-1 1 0 0];
    lx = [0 0 -1 1];

    while 1
        landa = land;
        sPast = sum(Past,3);
        for n = 1:N
            a = A(n);
            past = Past(:,:,n);
            fill(a.y,a.x) = 0;
            past(a.y,a.x) = past(a.y,a.x) + 1;
            troph = fox + past/100 + (sPast/100 - past/100)* avoidOther;
            %troph(a.y,a.x) = troph(a.y,a.x)+.01;
            curCol = land(a.y,a.x,:);
            land(a.y,a.x,:) = curCol(:)+uint8(colA(n,:)*10)';
            ny = ly + a.y;
            nx = lx + a.x;
            nid = sub2ind(siz,ny,nx);
            vals = troph(nid);
            vals = vals + fill(nid)*100;
            targ = find(vals == min(vals));
            a.y = ny(targ);
            a.x = nx(targ);         
            fill(a.y,a.x) = 1;
            landa(a.y,a.x,:) = colA(n,:)*255;
            A(n) = a;
            Past(:,:,n) = past;
        end %run N
        image(landa), pause(.01)
        if sum(sum(sum(Past,3)>0))>(fsize^2 * .5), break, end
        
    end
    image(land)
    pause(5)
end




