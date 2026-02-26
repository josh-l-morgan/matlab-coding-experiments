%function[] = glibbit03()
global userIn
colormap gray(256)
ys = 200;
xs = 400;
buf = 10;

    winXrad = 20 ;
    winYrad = 20 ;
tic

clf
figure('KeyPressFcn',@parseInputs)


%% Make dirt
if ~exist('dirt')
    dirt = double(rand(ys,xs)<.1);
    
    disk1 = fspecial('disk',10);
    dirt = imfilter(dirt,disk1);
    dirt = dirt<(mean(dirt(:)));
    
    
    image(dirt*1000)
    [dirt dy dx] = dirtFall(dirt);
    dirt = dirt + (rand(ys,xs)<.1);
    [dirt dy dx] = dirtFall(dirt);
end

col.dirt = [.08 .05 .03]*3;

%% Get toad
toadPic = imread('\toad.png');
toadPic = imresize(toadPic,.1);
[iys ixs izs] = size(toadPic);
imInd = find(toadPic);
[iy ix ic] = ind2sub(size(toadPic),imInd);
iy = iys - iy+1;
iy = iy - mean(iy);
ix = ix - mean(ix);
iv = toadPic(imInd);

nearAngles = ([1:8]+4) * (pi/4);
nearAngles([1 8 7]) = nearAngles([5 4 3]);

%% User inputs

userIn.auto = 0;

%%
field = zeros(ys,xs);
nearSE26 = strel('rectangle',[3 3]);

actList = {'jump','dig','crawl','freeze'}

t.x = xs/2;
t.y = ys-buf;
t.var.fx =1;
t.var.fy = 2;
t.vx = 0;
t.vy = 0;
t.d = 4;
t.act = 'dig'
t.stuck = 0;
t.targX = 0;
t.targY = 0;
t.moving = 0;
t.mem.digTime = 0;
t.mem.lastX = 0;
t.var.digTime = 30;
t.var.jumpSlope = 2;
t.var.jumpForce = 1;
t.mem.open  = 0;

col.toad = [1 0 0];
gravity = 1;
crawlSpeed = .8;
digSpeed = .3;

%{
Turn, walk, jump, freeze,dig
%}
%% Structures
nearShiftY = [ -1 -1 -1 0 1 1  1  0 ];
nearShiftX = [ -1  0  1 1 1 0 -1 -1];
dNear = [8 1 2; 1 2 3 ; 2 3 4; 3 4 5; 4 5 6; 5 6 7; 6 7 8 ; 7 8 1];
revDir = [5 6 7 8 1 2 3 4 ];


userIn.d = t.d;
userIn.act = t.act'
while 1
    
    if ~userIn.auto
     
    t.d = userIn.d;
    t.act = userIn.act;
%     if ~t.moving
%         t.act = 'freze';
%     end
    end
    
    if dirt(round(t.y),round(t.x))
        dirt(round(t.y),round(t.x)) = 0;
        disp('inside dirt error')
    end
    
    %%calculate field
    edgeDirt = (imdilate(dirt>0,nearSE26)>0)&~(dirt>0);
    depth = flipud(cumsum(flipud(dirt),1));
    light = 256 - depth * 50;
    image(light)
    
    %%touch
    forwardDir = [nearShiftY(dNear(t.d,:));nearShiftX(dNear(t.d,:))];
    touchForward = [forwardDir(1,:)+ round(t.y) ; forwardDir(2,:)+ round(t.x)];
    tF = sub2ind([ys xs],touchForward(1,:),touchForward(2,:));
    
    upDir = [nearShiftY(dNear(6,:));nearShiftX(dNear(6,:))];
    touchUp = [upDir(1,:)+ round(t.y) ; upDir(2,:)+ round(t.x)];
    tU = sub2ind([ys xs],touchUp(1,:),touchUp(2,:));
    
    nearX = round(nearShiftX + t.x);
    nearY = round(nearShiftY + t.y);
    nearInd = sub2ind([ys xs],nearY,nearX);
    nearDirt = dirt(nearInd);
    nearEdge = edgeDirt(nearInd);
    
    %%choose behavior
    if (t.stuck >10) | (rand < .001)
        t.d = ceil(rand * 8);
        t.act = actList{ceil(rand*length(actList))};
        disp(t.act)
    end
    
    %%is covered? switch jump crawl accordingly
    if sum(dirt(tU))
        t.mem.open =  0;
    else
        t.mem.open = t.mem.open + 1;
    end
    
    
%     if strcmp(t.act,'jump') && ~t.mem.open
%         t.act = 'crawl';
%     end
    
    switch t.act
        case 'crawl'
            
            %%execute crawl
            
            % check against target
            if edgeDirt(round(t.y),round(t.x)) && (t.targX * t.targY)
                if xor((t.targX - t.x)>0,(t.vx)>0) | (t.x == t.targX)
                    t.x = t.targX;
                    t.vx = 0;
                end
                if xor((t.targY - t.y)>0,(t.vy)>0) | (t.x == t.targX)
                    t.y = t.targY;
                    t.vy = 0;
                end
                
                if ~t.vx && ~t.vy
                    t.moving = 0;
                end
            end
            
            if ~t.moving
                
                if edgeDirt(tF(2))
                    goodDir = 2;
                else
                    forwardDirt = find(edgeDirt(tF));
                    if ~isempty(forwardDirt)
                        goodDir = forwardDirt(ceil(rand*length(forwardDirt)));
                    else
                        goodDir = 0;
                    end
                end
                
                if goodDir
                    t.vy = forwardDir(1,goodDir) * crawlSpeed;
                    t.vx = forwardDir(2,goodDir) * crawlSpeed;
                    t.targX =  touchForward(2,goodDir);
                    t.targY = touchForward(1,goodDir);
                    t.moving = 1;
                else
                    t.d = ceil(rand * 8);
                    t.moving = 0;
                end
                
            end
            
            
            
        case 'dig'
            %%execute dig
            if t.mem.digTime> t.var.digTime
                t.mem.digTime = 0;
                t.act = 'crawl';
            end
            % check against target
            if edgeDirt(round(t.y),round(t.x)) && (t.targX * t.targY)
                if xor((t.targX - t.x)>0,(t.vx)>0) | (t.x == t.targX)
                    t.x = t.targX;
                    t.vx = 0;
                end
                if xor((t.targY - t.y)>0,(t.vy)>0) | (t.y == t.targY)
                    t.y = t.targY;
                    t.vy = 0;
                    
                end
                
                if ~t.vx && ~t.vy
                    t.moving = 0;
                    t.targY = 0;
                    t.targX = 0;
                end
            end
            
            
            if ~t.moving
                
                forwardDirt = dirt(tF);
                fromDirt = find(forwardDirt ==1);
                if isempty(fromDirt)
                    fromDirt = find(forwardDirt >1);
                end
                if ~isempty(fromDirt)
                    
                    fromDirt = fromDirt(ceil(rand*length(fromDirt)));
                    fromInd = sub2ind([ys xs] , touchForward(1,fromDirt),touchForward(2,fromDirt));
                    dirt(fromInd) = dirt(fromInd) - 1;
                    nearDirt = dirt(nearInd);
                    nearDirt(nearInd == fromInd) = -10000000;
                    
                    toDirt = find(nearDirt ==1);
                    if isempty(toDirt)
                        toDirt = find(nearDirt >-100);
                    end
                    toDirt = toDirt(ceil(rand*length(toDirt)));
                    %if t.stuck>100,pause,end
                    dirt(nearY(toDirt),nearX(toDirt)) = dirt(nearY(toDirt),nearX(toDirt)) + 1;
                    if dirt(fromInd)< 1 ;
                        t.vx = forwardDir(2,fromDirt)* digSpeed;
                        t.vy = forwardDir(1,fromDirt) * digSpeed;
                        t.targX =  touchForward(2,fromDirt);
                        t.targY = touchForward(1,fromDirt);
                        t.moving = 1;
                        t.mem.digTime = t.mem.digTime + 1;
                        
                    end
                end
            end
            if ~t.moving
                t.stuck = t.stuck + 1;
                t.d = ceil(rand * 8);
                
            end
            
            
        case 'jump'
            %%execute jump
            if ~t.moving
                if dirt(round(t.y-1),round(t.x))
                    if t.x == t.mem.lastX %didnt move
                        dy = t.var.jumpSlope*2;
                        
                    else
                        dy = t.var.jumpSlope;
                    end
                    
                    dx = forwardDir(2,2);
                    if dx == 0
                        t.d = ceil(rand* 8);
                    end
                    t.vx =  dx * t.var.jumpForce * (1+rand/3);
                    t.vy =  dy * t.var.jumpForce  * (1+rand/3);
                    t.moving = 1;
                    t.targX = 0;
                    t.targY = 0;
                    
                end
            end
    end % end act switch
    
    %%gravity
    if dirt(round(t.y)-1,round(t.x)) == 0;
        t.vy = t.vy - gravity;
        t.moving = 1;
    end
    
    %%move
    if t.moving
        t.mem.lastX = t.x;
        jumpDist = sqrt(t.vx^2+t.vy^2);
        t.stuck = t.stuck + 1;
        
        steps = ceil(jumpDist);
        for j = 1:steps %test path
            tempX = t.x+ t.vx/steps;
            tempY = t.y + t.vy/steps;
            bump = 0;
            if (tempX<buf)
                t.vx = 0; t.d = revDir(t.d);
                t.x = buf;break
            elseif (tempX>(xs-buf))
                t.vx = 0; t.d = revDir(t.d);
                t.x = xs-buf; break
            elseif (tempY<buf)
                t.vy = 0; t.d = revDir(t.d);
                t.y = buf;break
            elseif(tempY>(ys-buf))
                t.vy = 0; t.d = revDir(t.d);
                t.y = ys-buf;break
            elseif dirt(round(tempY),round(tempX))
                t.vy = 0; t.vx = 0;
                t.y = round(t.y);
                t.x = round(t.x);break
            end
            t.stuck = 0;
            t.x = tempX;
            t.y = tempY;
        end
        
        if t.stuck
            t.x = round(t.x);
            t.y = round(t.y);
            t.moving = 0;
        end
    end
    %
    %     if ~(t.vx | t.vy)
    %         t.x = round(t.x);
    %         t.y = round(t.y);
    %     end
    %
    
    
    
    %% image
    skyCol = [.5 .4 .8];
    field = zeros(ys,xs,3)*1000;
    fieldChan = zeros(ys,xs);
    for c = 1:3;
        fieldChan = light * skyCol(c);
        fieldChan(dirt>0) =  dirt(dirt>0)*col.dirt(c)*256;
        field(:,:,c) = fieldChan;
    end
    upScale = 4;
    
    field = imresize(field,upScale,'nearest');
    
    if nearShiftX(t.d) == -1
        flipIx = ix * -1;
    else
        flipIx = ix;
    end
    rix = flipIx * cos(nearAngles(t.d)) - iy * sin(nearAngles(t.d));
    riy = flipIx * sin(nearAngles(t.d)) + iy * cos(nearAngles(t.d));
    
    toadPosX = rix  + t.x * upScale;
    toadPosY = riy + t.y * upScale;
    toadInds = sub2ind(size(field),round(toadPosY),round(toadPosX),ic);
    field(toadInds) = iv;
    
    window = round([t.y - winYrad t.y + winYrad ; t.x - winXrad t.x + winXrad]* upScale) ;
    
    borders = [buf ys - buf; buf xs - buf] * upScale;
    
    if window(1,1)<borders(1,1), window(1,:) = window(1,:) -  (window(1,1)-borders(1,1)); end
    if window(1,2)>borders(1,2), window(1,:) = window(1,:) -  (window(1,2)-borders(1,2)); end
    if window(2,1)<borders(2,1), window(2,:) = window(2,:) -  (window(2,1)-borders(2,1)); end
    if window(2,2)>borders(2,2), window(2,:) = window(2,:) -  (window(2,2)-borders(2,2)); end
    
    
    
    showField = uint8(flipdim(field(buf:end-buf,buf:end-buf,:),1));
    showField = uint8(flipdim(field(window(1,1):window(1,2),...
        window(2,1):window(2,2),:),1));
    
    image(showField),
    pause(.01)
    
end


%{
function[dirt dy dx] = dirtFall(dirt);

[dy dx] = find(dirt);
[dy idx ] = sort(dy,'ascend');
dx = dx(idx);
moved = 1
slope = 0;
while moved >0
    moved = 0;
    for i = 1:length(dy)
        try
            if ~dirt(dy(i)-1,dx(i))
                dirt(dy(i)-1,dx(i)) = 1;
                dirt(dy(i),dx(i)) = 0;
                moved = moved + 1;
                dy(i) = dy(i)-1;
                
            else
                shift = ceil(rand*2)*2-3;
                if ~dirt(dy(i)-1,dx(i)+shift)
                    dirt(dy(i)-1,dx(i)+shift) = 1;
                    dirt(dy(i),dx(i)) = 0;
                    dy(i) = dy(i)-1;
                    dx(i)  = dx(i) + shift;
                    
                end
            end
        end
        
    end
            image(flipud(dirt)*1000),pause(.01)

end
%}