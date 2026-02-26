
ys = 100;
xs = 200;
buf = 10;
tic
%% Make dirt
if 1%~exist('dirt')
    dirt = double(rand(ys,xs)<.1);
    
    disk1 = fspecial('disk',5);
    dirt = imfilter(dirt,disk1);
    dirt = dirt<(mean(dirt(:)));
    image(dirt*1000)
    [dirt dy dx] = dirtFall(dirt);
    dirt = dirt + (rand(ys,xs)<.1);
    [dirt dy dx] = dirtFall(dirt);
    
    col.dirt = [.3 .2 .1];
end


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
t.dx = 0;
t.dy = 0;
t.act = 'freeze'
t.stuck = 0;
t.targX = 0;
t.targY = 0;
t.moving = 0;

col.toad = [1 0 0];
gravity = .3;
crawlSpeed = .4;
digSpeed = .2;

%{
Turn, walk, jump, freeze,dig
%}
%% Structures
nearShiftY = [ -1 -1 -1 0 1 1  1  0 ];
nearShiftX = [ -1  0  1 1 1 0 -1 -1];
dNear = [8 1 2; 1 2 3 ; 2 3 4; 3 4 5; 4 5 6; 5 6 7; 6 7 8 ; 7 8 1];
revDir = [5 6 7 8 1 2 3 4 ];



for r = 1:100000
    
    
    %%calculate field
    edgeDirt = (imdilate(dirt>0,nearSE26)>0)&~(dirt>0);
    
    
    %%touch
%     touchForward = round([t.x+t.dx + [0 0 0]; [t.y-1 t.y t.y+1]]);
%     touchBackward = round([t.x-t.dx + [0 0 0]; [t.y-1 t.y t.y+1]]);
%     tF = sub2ind([ys xs],touchForward(2,:),touchForward(1,:));
%     tB = sub2ind([ys xs],touchBackward(2,:),touchBackward(1,:));
%     touchUp = round([t.y+1 + [0 0 0]; [t.x-1 t.x t.x+1]]);
%     touchDown = round([t.y-1 + [0 0 0]; [t.x-1 t.x t.x+1]]);
%     tU = sub2ind([ys xs],touchUp(1,:),touchUp(2,:));
%     tD = sub2ind([ys xs],touchDown(1,:),touchDown(2,:));
%     
    forwardDir = [nearShiftY(dNear(t.d,:));nearShiftX(dNear(t.d,:))];
    touchForward = [forwardDir(1,:)+ round(t.y) ; forwardDir(2,:)+ round(t.x)];
    tF = sub2ind([ys xs],touchForward(1,:),touchForward(2,:));
    
    nearX = round(nearShiftX + t.x);
    nearY = round(nearShiftY + t.y);
    nearInd = sub2ind([ys xs],nearY,nearX);
    nearDirt = dirt(nearInd);
    nearEdge = edgeDirt(nearInd);
    
    
    %%choose behavior
    if (t.stuck >10) | (rand < .002)
        t.act = actList{ceil(rand*length(actList))};
        t.dx = (ceil(rand*2)*2)-3;
        disp(t.act)
    end
    
    switch t.act
        case 'crawl'
            
            %%execute crawl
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
                    t.moving = 1;
                else
                   t.d = ceil(rand * 8); 
                   t.moving = 0;
                end
            end
            
        case 'exit'
            %%execute exit
            if ~t.moving
                noDirt = find(nearDirt ==0);
                if ~isempty(noDirt)
                    noDirt = noDirt(ceil(rand*length(noDirt)));
                    t.x = nearX(noDirt);
                    t.y = nearY(noDirt);
                    t.moving = 1;
                end
            end
            
        case 'dig'
            %%execute dig
            if ~t.moving
                nearX = round(nearShiftX + t.x);
                nearY = round(nearShiftY + t.y);
                nearInd = sub2ind([ys xs],nearY,nearX);
                nearDirt = dirt(nearInd);
                
                fromDirt = find(nearDirt ==1);
                if isempty(fromDirt)
                    fromDirt = find(nearDirt ==2);
                end
                if ~isempty(fromDirt)
                    
                    fromDirt = fromDirt(ceil(rand*length(fromDirt)));
                    
                    toDirt = find(nearDirt ==1);
                    if isempty(toDirt)
                        toDirt = find(nearDirt >-100);
                    end
                    toDirt = toDirt(ceil(rand*length(toDirt)));
                    
                    dirt(nearY(fromDirt),nearX(fromDirt)) = dirt(nearY(fromDirt),nearX(fromDirt)) - 1;
                    dirt(nearY(toDirt),nearX(toDirt)) = dirt(nearY(toDirt),nearX(toDirt)) + 1;
                    if dirt(nearY(fromDirt),nearX(fromDirt))< 1 ;
                        t.vx = nearShiftX(fromDirt)* digSpeed;
                        t.vy = nearShiftY(fromDirt) * digSpeed;
                        t.moving = 1;
                    end
                end
            end
            if ~t.moving
                t.stuck = t.stuck + 1;
            end
            
            
        case 'jump'
            %%execute jump
            if ~t.moving
                if dirt(round(t.y-1),round(t.x))
                    t.var.fx = rand * 2 + .5;
                    t.var.fy = rand * 2 + .5;
                    t.vx =  t.var.fx * t.dx * (1+rand/3);
                    t.vy =  t.var.fy * (1+rand/3);
                    t.moving = 1;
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
        jumpDist = sqrt(t.vx^2+t.vy^2);
        t.stuck = t.stuck + 1;
        
        steps = ceil(jumpDist);
        for j = 1:steps %test path
            tempX = t.x+ t.vx/steps;
            tempY = t.y + t.vy/steps;
            bump = 0;
            if (tempX<buf)
                t.vx = 0; t.dx = -t.dx;
                t.x = buf;break
            elseif (tempX>(xs-buf))
                t.vx = 0; t.dx = -t.dx;
                t.x = xs-buf; break
            elseif (tempY<buf)
                t.vy = 0;
                t.y = buf;break
            elseif(tempY>(ys-buf))
                t.vy = 0;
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
    
    
    %% events
    if rand<.0001
        [dirt dy dx] = dirtFall(dirt);
    end
    
    
    field = zeros(ys,xs,3);
    for c = 1:3;
        field(:,:,c) = field(:,:,c) + dirt*col.dirt(c)*256;
        field(round(t.y),round(t.x)) = field(round(t.y),round(t.x)) + col.toad(c)*256;
        
    end
    showField = uint8(flipdim(field(buf:end-buf,buf:end-buf,:),1));
    image(showField),
    pause(.01)
    
end