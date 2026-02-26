
ys = 100;
xs = 200;
buf = 10;

%% Make dirt
if ~exist('dirt')
    dirt = double(rand(ys,xs)<.1);
    
    disk1 = fspecial('disk',15);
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

t.x = xs/2;
t.y = ys-buf;
t.fx =1;
t.fy = 2;
t.vx = 0;
t.vy = 0;
t.dx = 1;
t.dy = 0;
t.jump = 0;
t.busy = 0;
t.dig = 0;
t.crawl = 0;
t.exit = 0;
t.stuck = 0;

col.toad = [1 0 0];
gravity = .5;
crawlSpeed = .2;


%{
Turn, walk, jump, freeze,dig
%}
%% Structures
nearShiftX = [-1 -1 -1 0 0 1 1 1];
nearShiftY = [-1 0 1 -1 1 -1 0 1];


for r = 1:100000
    
    %%touch
    touchForward = round([t.x+t.dx + [0 0 0]; [t.y-1 t.y t.y+1]]);
    touchBackward = round([t.x-t.dx + [0 0 0]; [t.y-1 t.y t.y+1]]);
    tF = sub2ind([ys xs],touchForward(2,:),touchForward(1,:));
    tB = sub2ind([ys xs],touchBackward(2,:),touchBackward(1,:));
    touchUp = round([t.y+1 + [0 0 0]; [t.x-1 t.x t.x+1]]);
    touchDown = round([t.y-1 + [0 0 0]; [t.x-1 t.x t.x+1]]);
    tU = sub2ind([ys xs],touchUp(1,:),touchUp(2,:));
    tD = sub2ind([ys xs],touchDown(1,:),touchDown(2,:));
    
    
    %%choose behavior
    if dirt(round(t.y)-1,round(t.x)) & ~t.busy
        if t.stuck >10
            t.dig = 1;
        else
        if 1
            t.crawl = 1;
        elseif (rand<.01) % jump
            t.vx = 0;
            t.jump = 1;
            t.busy = 1;
            t.fx = rand * 2 + .5;
            t.fy = rand * 2 + .5;
        else % dig
            t.dig = 1;
        end
        end
    end
    
    
   %%execute crawl
   if t.crawl
   forwardDirt = find(dirt(tF)==0,1,'first');
   if ~isempty(forwardDirt)
       t.vy = (forwardDirt -2) * crawlSpeed;
       t.vx = t.dx * crawlSpeed;
   end
   end
    
    
    %%execute exit
    if t.exit
     try
            nearX = nearShiftX + t.x;
            nearY = nearShiftY + t.y;
            nearInd = sub2ind([ys xs],nearY,nearX);
            nearDirt = dirt(nearInd);
            noDirt = find(nearDirt <1);
            noDirt = noDirt(ceil(rand*length(noDirt)));
            t.x = nearX(noDirt);
            t.y = nearY(noDirt);
     end
    end
    
    %%execute dig
    if t.dig
       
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
                
                toDirt = find(nearDirt >0);
                if isempty(toDirt)
                    toDirt = find(nearDirt == 1);
                end
                toDirt = toDirt(ceil(rand*length(toDirt)));
                
                dirt(nearY(fromDirt),nearX(fromDirt)) = dirt(nearY(fromDirt),nearX(fromDirt)) - 1;
                dirt(nearY(toDirt),nearX(toDirt)) = dirt(nearY(toDirt),nearX(toDirt)) + 1;
                if dirt(nearY(fromDirt),nearX(fromDirt))< 1 ;
                    t.x = nearX(fromDirt);
                    t.y = nearY(fromDirt);
                end
            end
        
    end
    
    
    %%execute jump
    if t.jump
        t.jump = 1;
        t.fx = rand * 2 + .5;
        t.fy = rand * 2 + .5;
        t.jump = 0;
        t.vx =  t.fx * t.dx * (1+rand/3);
        t.vy =  t.fy * (1+rand/3);
    end
    
    %%gravity
    if ~dirt(round(t.y)-1,round(t.x))
        t.vy = t.vy - gravity;
    else
        t.vy(t.vy<0) = 0;
    end
    
    %%move    
    jumpDist = sqrt(t.vx^2+t.vy^2);
    if jumpDist ==0;
        t.stuck = t.stuck + 1;
    else
        t.stuck = 0;
    end
    t.stuck
    steps = ceil(jumpDist);
    for j = 1:steps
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
            t.y = round(t.y); break
        end
        
        t.x = tempX;
        t.y = tempY;
    end
%     
%     if ~(t.vx | t.vy)
%         t.x = round(t.x);
%         t.y = round(t.y);
%     end
%     
    
    
    field = zeros(ys,xs,3);
    for c = 1:3;
        field(:,:,c) = field(:,:,c) + dirt*col.dirt(c)*256;
        field(round(t.y),round(t.x)) = field(round(t.y),round(t.x)) + col.toad(c)*256;
        
    end
    showField = uint8(flipdim(field(buf:end-buf,buf:end-buf,:),1));
    image(showField),
    pause(.01)
    
end