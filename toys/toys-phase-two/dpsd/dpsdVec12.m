
clear all
colormap gray(255)
close gcf
f = figure('position',[1053 65 543 906]);
% profile clear
% profile on

'Add snap strength and increase for tetrahedrans. add node tagging'

%% define particles
num = 1000;
type1Frac = 0;
saltRad = 75;
maxEdges = 100;

%% record
shouldWrite = 1;
springDir = 'D:\Models\writeDpsd\';
foldTag = '250nodes';
imageFreq = 5;

%% environmental forces
fK = 1; %scale all forces
wallBounce = 1;
acc = fK * 1;
grav = fK * .001;
plateRand = fK * 0;
shake = 0; %frequency of shakes
blast = 0; % Frequency of blasts

%% edge variables
slowEnough = 1;
edgeSlow = 0;
edges = [];%[1 2; 1 3; 1 4; 2 3 ; 2 4; 3 4];

%% dampenings
edgeLoss = 0; 
maxSpeed = 100000000;
vKeep = .999;

%% salt forces
bump = fK * .5;
pull = fK * .1;
bumpDist = saltRad * 1;
pullDist = saltRad * 1;
touchDist = saltRad * 1.5;
snapDist = saltRad * 1.5;

%% Field effects
repulse = fK * 0;
attract = fK * 0;
repDist = saltRad;
attDist = saltRad;

%% environment 
fsize = 1000;
tempCycle = 5000;

%% render
spinStep =  .01;
targRate = 16;
markerCol = [1 0 1; 0 1 0];
patchEdgeColor = [1 1 1];%[.3 .4 .5];%'none';
markerSize = 2;
faceColor = [.6 0 .2];
faceAlpha = 0.5;
plotEdges = 0;
plotNodes = 1;
plotPatch = 1;
patchEdges = 0;

%% set up constants
reps = tempCycle*16;

Ysize = fsize;
Xsize = fsize;
Zsize = fsize *3;
wall = repmat([Ysize Xsize Zsize],[num 1]);
salt = zeros(Ysize, Xsize);
%%vol = zeros(Ysize,Xsize,Zsize);
if 0
    pos = rand(num,3) .* repmat([Ysize Xsize Zsize],[num 1]);
elseif 0
   pos = randn(num,3) + repmat([Ysize/2 Xsize/2 Zsize/2],[num 1]);
elseif 0
  pos = rand(num,3) .* repmat([Ysize Xsize Zsize/2],[num 1]);
elseif 1
  pos = rand(num,3) .* repmat([Ysize Xsize Zsize *3/4],[num 1]) ...
      + repmat([0 0 Zsize*3/4],[num 1]);

end

vec = rand(num,3)*acc-acc/2 * 0;
type = ones(num,1)*2;
type(1:round(type1Frac*num)) = 1;
xAng = 0;
temp = acc;
corners = [0 0 0; Ysize 0 0; Ysize Xsize 0; 0 Xsize 0];
borders = [1 2; 1 4; 2 3; 3 4];
colSteps = [0:1/100:1]';
bluered = [colSteps colSteps * 0 flipud(colSteps)  ] * .9;
lastImageTime = tic;
lastImageRep = 0;
maskDirCon = zeros(num,num);
for y = 1:num,for x = 1:num,if y<x, maskDirCon(y,x) = 1; end,end,end
imNum = 0;
scatter3(1,1,1);
cl = camlight('right');

if type1Frac
    canCon = repmat(type',[num 1]) ~= repmat(type,[1 num]);
else
    canCon = ones(num,num);
end

writeDir = [springDir foldTag '\'];
if shouldWrite
    for c  = 1:100000;
        if ~exist(writeDir,'dir'),
            mkdir(writeDir);
            break
        else
            writeDir = [springDir foldTag num2str(c) '\'];
        end
    end
end


useTemp = sin(([1:reps]/tempCycle*pi)+pi/2);
useTemp = 1-abs(useTemp);
useTemp = useTemp.^1;
useTemp = useTemp*acc;
shortTemp = ((sin(([1:reps]/tempCycle*pi*30))))* acc* 0;
useTemp = useTemp+shortTemp;
useTemp(useTemp>acc)=acc;
useTemp(useTemp<0) = 0;
plot(useTemp)


%% run simulation
for r = 1 : reps
    tic
    temp = useTemp(r);
    
    if 0
        histE = hist(edges(:),1:num);
        tooMany = histE < (maxEdges);
        edgeNum = histE(edges) - maxEdges;
        edgeNum(edgeNum<0) = 0;
        dangerEdge = sum(edgeNum,2);
    end
    
    
    %% Make connectivity graph .001
    
    if ~isempty(edges)
        edgeInd = sub2ind([num num], edges(:,1),edges(:,2));
    else
        edgeInd = [];
    end
    con = zeros(num,num);
    con(edgeInd) = 1;
    
    
    %% make distance matricies 0.0015 or .005
    
    if 0 %if matlab version allows
        yDif = pos(:,1)-pos(:,1)';
        xDif = pos(:,2)-pos(:,2)';
        zDif = pos(:,3)-pos(:,3)';
    else
        posP1 = permute(pos,[1 3 2]);
        posP2 = permute(pos,[3 1 2]);
        pos1 = repmat(posP1,[1 num 1]);
        pos2 = repmat(posP2,[num 1 1]);
        dif = pos1 - pos2;
        yDif = dif(:,:,1); xDif = dif(:,:,2); zDif = dif(:,:,3);
    end
    
    sumDif = abs(yDif) + abs(xDif) + abs(zDif);
    dist = sqrt((yDif.^2) + (xDif.^2) + (zDif.^2));
    
    
    
    %% salts bump each other 0.001
    %bumpForce = bump * 1./(1+(dist/bumpDist).^4);
    bumpForce = bump * (dist<bumpDist);
    yPush = yDif ./ sumDif .* bumpForce;
    xPush = xDif ./ sumDif .* bumpForce;
    zPush = zDif ./ sumDif .*  bumpForce;
    
    yPush(isnan(yPush)) = 0;
    xPush(isnan(xPush)) = 0;
    zPush(isnan(zPush)) = 0;
    
    vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
    vec = vec + vecPush;
    
    
    %% salts touch and make edges 0.0001
    
    if 0
        tooManyMat = repmat(tooMany,[num 1]) & repmat(tooMany',[1 num]);
    else
        tooManyMat = con*0+1;
    end
    
    touchCon = (dist>0) & (dist<=touchDist) & tooManyMat & ...
        ~con & maskDirCon & canCon;
    [y x] = find(touchCon>0);
    
    newEdges = [y x];
    
    
    edges = cat(1,edges,newEdges);
    
    
    
    %% Edge elimination 0.00005
    if ~isempty(edges)
        %%stocastic edge loss based on length and number of edges
        if 0
            edgeLength = sqrt((pos(edges(:,1),1)-pos(edges(:,2),1)).^2 + (pos(edges(:,1),2)-pos(edges(:,2),2)).^2 ...
                + (pos(edges(:,1),3)-pos(edges(:,2),3)).^2);
            dangerLength = (edgeLength-pullDist) / (snapDist - pullDist);
            dangerLength(dangerLength<0) = 0;
            risk = (dangerEdge .* dangerLength).^2 > rand(size(dangerEdge));
            edges = edges(~risk,:);
        end
        
        %%random edge loss
        eRand = rand(size(edges,1),1);
        edges = edges(eRand>edgeLoss,:);
        
        %%snap based on snap distance
        if ~isempty(edges)
            edgeInd = sub2ind([num num],edges(:,1),edges(:,2));
            edgeDist = dist(edgeInd);
            edges = edges(edgeDist<snapDist,:);
        end
    end
    
    %% Edge attract 0.001
    
    % pullForce = pull * (dist/pullDist);
    %pullForce = pull * (dist/pullDist);%*0+1);;%(1+(dist/pullDist));
    pullForce = pull * (dist>pullDist);
    pullForce = pullForce .* (con+con');
    
    yPull = yDif./sumDif.*pullForce;
    xPull = xDif./sumDif.*pullForce;
    zPull = zDif./sumDif.*pullForce;
    
    yPull(isnan(yPull)) = 0;
    xPull(isnan(xPull)) = 0;
    zPull(isnan(zPull)) = 0;
    
    vecPull = [sum(yPull,2) sum(xPull,2) sum(zPull,2)];
    vec = vec - vecPull;
    
    %% Repulse all push against all
    
    if repulse
        repForce = repulse * 1./(1+(dist/repDist).^4);
        
        yPush = yDif./sumDif.*repForce;
        xPush =xDif./sumDif.*repForce;
        zPush = zDif./sumDif.*repForce;
        
        yPush(isnan(yPush)) = 0;
        xPush(isnan(xPush)) = 0;
        zPush(isnan(zPush)) = 0;
        
        vecPush = [sum(yPush,2) sum(xPush,2) sum(zPush,2)];
        vec = vec + vecPush;
    end
    
     %% Attract all push against all
    
    if attract
        attForce = attract * 1./(1+(dist/attDist).^2);
        
        yPull = yDif./sumDif.*attForce;
        xPull = xDif./sumDif.*attForce;
        zPull = zDif./sumDif.*attForce;
        
        yPull(isnan(yPull)) = 0;
        xPull(isnan(xPull)) = 0;
        zPull(isnan(zPull)) = 0;
        
        vecPull = [sum(yPull,2) sum(xPull,2) sum(zPull,2)];
        vec = vec - vecPull;
    end
    
    
    %% shake
    if ~mod(r,shake) & shake
       'shake' 
        vec(:,2) = vec(:,2)+100;
    end
    if ~mod(r,blast) & blast
        vec = vec + randn(size(vec))*100;
    end
    
    
    %% move 0.0004
    
       
    vec = (vec + rand(num,3) * temp - temp/2) * vKeep;
    vec(:,3) = vec(:,3) - grav;
    
    %%speed limit
    speed = sqrt(vec(:,1).^2 + vec(:,2).^2 + vec(:,3).^2);
    tooFast = speed>maxSpeed;
    vec(tooFast,:) = vec(tooFast,:).* repmat(maxSpeed./speed(tooFast),[1 3]);
    
    pos = pos + vec;
    
    
    %% Plate
    %     hotPlate = pos(:,1)<1;
    %     vec(hotPlate,:) = (vec(hotPlate,:) + rand(sum(hotPlate),3) * plateRand * temp - plateRand/2*temp);
    %     vec(hotPlate,1) = abs(vec(hotPlate,1));
    %     pos(hotPlate) = 1;
    
    %% Wall 0.00002
    
    vec(pos<1) = vec(pos<1) * -1 * wallBounce;
    vec(pos>wall) = vec(pos>wall) * -1 * wallBounce;
    pos(pos<1) = 1;
    pos(pos>wall) = wall(pos>wall);
    pos(isnan(pos)) = 1;
    toc
    
    %% show 0.05
    
    ifRate =  1/toc(lastImageTime);
    itRate = (r-lastImageRep);
    if itRate>=imageFreq
        while ifRate>targRate
            pause(.01)
            ifRate =  1/toc(lastImageTime);
            
        end
    end
    
    if (itRate>=imageFreq) & (ifRate<=targRate) %~(mod(r,imageFreq))
        
        lastImageTime = tic;
        lastImageRep = r;
        clf %cla
        set(gcf,'visible','on')
tic
        
        %% set up view
        xAng = xAng + spinStep;
        %view(xAng,15)
        camY = sin(xAng);
        camX = cos(xAng);
        elev = .1;
        
        %% 3D surface
        cl = camlight(xAng+45,180);
        %%find triads
        binCon1 = con + con'; % binary matrix
        binCon2 = permute(binCon1,[1 3 2]); % binary matrix shifted
        binCon3 = permute(binCon1,[3 2 1]); % binary matrix shift
        binConV = repmat(binCon1,[1 1 num]) .* repmat(binCon2,[1 num 1]) .* repmat(binCon3,[num 1 1]);  %3D matrix of secondary connections (Y to X and X to Z)
        binInd = find(binConV>0);
        [tY tX tZ] = ind2sub(size(binConV),binInd);
        
        inTriad = sum(binConV,3);
        notTriad = con &~(inTriad>0);
        [eY eX] = find(notTriad);
        diads = [eY eX];
        diVert = [eY eX eX]; 
        if plotEdges
            plot3([pos(diads(:,1),1) pos(diads(:,2),1)]',...
            [pos(diads(:,1),2) pos(diads(:,2),2)]',...
            [pos(diads(:,1),3) pos(diads(:,2),3)]','color',[1 1 1]);
        end
        
        if plotPatch
        fv.vertices = pos;
        fv.faces = [tY tX tZ];
        %fv.faces = cat(1,fv.faces,diVert);
        
        p = patch(fv);
        %       light1 = camlight;
        p.EdgeColor = patchEdgeColor;
        p.LineWidth = 1;
        p.FaceColor = faceColor;
        p.FaceLighting = 'flat';%'gouraud';%'flat';%
        p.AmbientStrength = .5;%.4;
        p.DiffuseStrength = .5;
        p.SpecularStrength = .5;
        p.SpecularExponent = 1;
        p.BackFaceLighting = 'unlit';
        p.FaceAlpha = faceAlpha;
        %
        % light1.Position = [camY,camX+1, elev+10];
        %light1.Position = [0,0, 10];
        
        %      light1.Color = [1 1 1];
        %      light2 = camlight;
        %      light2.Position = [camY,camX-1, elev+10];
        %      light2.Color = [1 1 1];
        end
        hold on
        
        
        
        
        %% 3D plots
        tempCol = bluered(ceil(temp*99/acc+1),:);
        plot3([corners(borders(:,1),1) corners(borders(:,2),1)]',...
            [corners(borders(:,1),2) corners(borders(:,2),2)]',...
            [corners(borders(:,1),3) corners(borders(:,2),3)]','color',...
            tempCol,'linewidth',2);
        hold on
        imNum = imNum + 1;
        
%         if plotEdges
%         plot3([pos(edges(:,1),1) pos(edges(:,2),1)]',...
%             [pos(edges(:,1),2) pos(edges(:,2),2)]',...
%             [pos(edges(:,1),3) pos(edges(:,2),3)]','color',[1 1 1]);
%         end
        
        if plotNodes
        for t = 1:max(type)
            use = type==t;
        scatter3(pos(use,1),pos(use,2),pos(use,3),markerSize,'o','markeredgecolor','none',...
            'markerfacecolor',markerCol(t,:));
        end
        end
        
        
        view([camY camX elev])
        set(gca,'CameraViewAngle',7,'projection','perspective')
        xlim([0 Xsize]);
        ylim([0 Ysize]);
        zlim([0 Zsize]);
        daspect([1 1 1]);
        axis off
        grid off
        set(gcf,'color',[0 0 0])
               

        pause(.0001)
        hold off
        
        maxDisplay =  1/toc(lastImageTime);
        
        disp(sprintf('FPS = %04.1f, reps = %d, maxDisplay = %04.3f',...
            ifRate,itRate,maxDisplay))
        toc
        tic
        if shouldWrite
            pngName = sprintf('%srep_%08.0f.png',writeDir,r);
            
                set(gcf,'PaperUnits','points','PaperPosition',[1 1 Xsize Zsize])
                set(gcf, 'InvertHardCopy', 'off');
          
          if 0
                print(gcf, pngName, '-dpng','-painters','-r72')
          elseif 1
              % Closer transparency
                print(gcf, pngName, '-dpng','-opengl','-r72')
          elseif 0
              print(gcf, pngName, '-dpng','-zbuffer','-r72')
          elseif 0
              print(gcf, pngName, '-dpdf')
          elseif 0
               saveas(gcf,pngName,'png') 
          elseif 0
              %screenCapture
              %export_fig utility
          end
            toc
            if 1
                    I = imread(pngName);
                    I = I(800:2100 , 200:900 ,:);
                    imwrite(I,pngName);
                    %image(I),
                    
                    
                    pause(.001)
                end

        end
        
    end
    
    
end


%{

 %%remove redundant edges
    if ~isempty(edges)
        size(edges,1)
        edges = sort(edges,2);
        eInd = sub2ind([num num],edges(:,1),edges(:,2));
        ueInd = unique(eInd);
        [e1 e2] = ind2sub([num num],ueInd);
        edges = [e1 e2];
        size(edges,1)

    end


%}
