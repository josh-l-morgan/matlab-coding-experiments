%% Type 1 are reserve nodes


clear all
colormap gray(255)
close gcf
fig = figure('position',[1335          79         543         906]);
% profile clear
% profile on

'Add snap strength and increase for tetrahedrans. add node tagging'

%% define particles
n.num = 3000;
n.numType = 3;
n.saltRad = 75;
n.maxEdges = 0;

%% record
shouldWrite = 0;
springDir = 'D:\Models\writeMeshNeurons\';
foldTag = 'reserveNodes';
shouldSave = 1;
saveDir = springDir;
saveTag = foldTag;

%% environmental forces
fK = 1; %scale all forces
e.wallBounce = 1;
e.acc = fK * 1;
e.grav = fK * .001;

%% edge variables
e.edgeSlow = 0;
e.edges = [];%[1 2; 1 3; 1 4; 2 3 ; 2 4; 3 4];

%% dampenings
e.vKeep = .99;

%% salt forces
f.bump = fK * .5;
f.pull = fK * .1;
f.bumpDist = n.saltRad * 1;
f.pullDist = n.saltRad * 1;
f.touchDist = n.saltRad * 1.5;
f.snapDist = n.saltRad * 1.5;

%% Field effects
f.repulse = fK * 0;
f.attract = fK * 0;
f.repDist = n.saltRad;
f.attDist = n.saltRad;

%% environment
e.fsize = 1000;
e.tempCycle = 10000;

%% render
r.imageFreq = 5;
r.spinStep =  .01;
r.targRate = 64;
r.markerCol = [1 1 0; 0 1 1];
r.patchEdgeColor = [1 1 1];%[.3 .4 .5];%'none';
r.markerSize = 2;
r.faceColor = [.6 0 .2; 0 .3 .8];
r.faceAlpha = 0.5;
r.plotEdges = 0;
r.plotNodes = 1;
r.plotPatch = 1;
r.patchEdges = 0;
r.triadMode = 1;


%% Events
eventTime = 00;


%% set up constants
e.reps = tempCycle*2;
e.maxSpeed = 100000000;


if numType> size(faceColor,1);
   faceColor = colormap(hsv(numType))* .8;
   markerCol = faceColor + .2;
end

e.Ysize = fsize;
e.Xsize = fsize;
e.Zsize = fsize *3;
e.wall = repmat([Ysize Xsize Zsize],[num 1]);
%%vol = zeros(Ysize,Xsize,Zsize);
if 1
    pos = rand(num,3) .* repmat([Ysize Xsize Zsize],[num 1]);
elseif 0
    pos = randn(num,3) + repmat([Ysize/2 Xsize/2 Zsize/2],[num 1]);
elseif 0
    pos = rand(num,3) .* repmat([Ysize Xsize Zsize/2],[num 1]);
elseif 0
    pos = rand(num,3) .* repmat([Ysize Xsize Zsize *3/4],[num 1]) ...
        + repmat([0 0 Zsize*3/4],[num 1]);
elseif 1
    pos = rand(num,3) .* repmat([Ysize Xsize Zsize],[num 1]);
    pos(:,3) = 1;
end

vec = rand(num,3)*acc-acc/2 * 0;
type = ceil([1:num]' * numType/num);

diads = [];
triads = [];

xAng = 0;

r.colMark = repmat(markerCol(1,:),[num 1]);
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
    if 0 %heterotypic
        canCon = repmat(type',[num 1]) ~= repmat(type,[1 num]);
    else
      	canCon = repmat(type',[num 1]) == repmat(type,[1 num]);
    end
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

saveName = [saveDir saveTag '.mat'];
for c  = 1:100000;
        if ~exist(saveName,'file')
            break
        else
            saveName = [saveDir saveTag num2str(c) '.mat'];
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
calcStart = tic;


e.useTemp = useTemp;

%% Store
mnResult.parameters.environment = e;
mnResult.parameters.forces = f;
mnResult.parameters.nodes = n;
mnResult.parameters.render = r;
mnResult.state.pos = pos;
mnResult.state.vec = vec;
mnResult.state.type = type;
mnResult.state.edges = edges;
mnResult.state.diads = diads;
mnResult.state.triads = triads;
mnResult.state.canCon = canCon;

load('D:\Models\writeDpsd\250nodes.mat')

%% run simulation
for r = 1 : reps
    temp = useTemp(r);
    
    if r == eventTime
        type(pos(:,3)<mean(pos(:,3))) = 1;
    end
    
    if maxEdges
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
    newEdges = sort(newEdges,2);
    edges = cat(1,edges,newEdges);
    
    if size(newEdges,1)>1000
        triadMode = 2;
    end
    triadMode = 1;
    
    if triadMode == 1
        newEdgeInd = sub2ind([num num],newEdges(:,1),newEdges(:,2));
        con(newEdgeInd) = 1;
        addTri = [];
        for e = 1:size(newEdges,1)
            ed = newEdges(e,:);
            conTo = con(ed(1),:) + con(ed(2),:)+ con(:,ed(1))' + con(:,ed(2))';
            third = find(conTo==2);
            if isempty(third)
                diads = cat(1,diads,ed);
            else
                newTri = cat(2,repmat(ed,[length(third) 1]),third');
                addTri = cat(1,addTri,newTri);
            end
        end
        
        
        if ~isempty(addTri)
            addTri = sort(addTri,2);
            triInd = sub2ind([num num num],addTri(:,1),addTri(:,2),addTri(:,3));
            triInd = unique(triInd);
            [y x z] = ind2sub([num num num], triInd);
            addTri = [y x z];
            triads = cat(1,triads,addTri);
        end
        
    end
    
    
    %% Edge elimination 0.00005
    lostEdges = [];
    if ~isempty(edges)
        %%stocastic edge loss based on length and number of edges
        if 0
            edgeLength = sqrt((pos(edges(:,1),1)-pos(edges(:,2),1)).^2 + (pos(edges(:,1),2)-pos(edges(:,2),2)).^2 ...
                + (pos(edges(:,1),3)-pos(edges(:,2),3)).^2);
            dangerLength = (edgeLength-pullDist) / (snapDist - pullDist);
            dangerLength(dangerLength<0) = 0;
            risk = (dangerEdge .* dangerLength).^2 > rand(size(dangerEdge));
            edges = edges(~risk,:);
            lostEdges = cat(1,lostEdges,edges(risk,:));
        end
        
        %%random edge loss
        if edgeLoss
            eRand = rand(size(edges,1),1);
            keepEdges = eRand>edgeLoss;
            edges = edges(keepEdges,:);
            lostEdges = cat(1,lostEdges,edges(~keepEdges,:));
        end
        
        %%snap based on snap distance
        if ~isempty(edges)
            edgeInd = sub2ind([num num],edges(:,1),edges(:,2));
            edgeDist = dist(edgeInd);
            keepEdges = edgeDist<snapDist;
            lostEdges = cat(1,lostEdges,edges(~keepEdges,:));
            edges = edges(keepEdges,:);
        end
        
        if triadMode == 1
            if ~isempty(lostEdges)
                lostEdgeInds = sub2ind([num num],lostEdges(:,1),lostEdges(:,2));
                if ~isempty(diads)
                    diadInds = sub2ind([num num],diads(:,1),diads(:,2));
                else
                    diadInds = [];
                end
                allLostDiads = zeros(length(diadInds),1);
                
                if ~isempty(triads)
                    ti1 = sub2ind([num num],triads(:,1),triads(:,2));
                    ti2 = sub2ind([num num], triads(:,2),triads(:,3));
                    ti3 = sub2ind([num num], triads(:,1),triads(:,3));
                    triadInds = [ti1 ti2 ti3];
                else
                    triadInds = [];
                end
                
                allLostTriads = zeros(length(triadInds),1);;
                
                for e = 1:size(lostEdges,1)
                    allLostTriads = allLostTriads + sum(triadInds==lostEdgeInds(e),2);
                    allLostDiads = allLostDiads + (diadInds == lostEdgeInds(e));
                end
                triads = triads(~allLostTriads,:);
                diads = diads(~allLostDiads,:);
                % triInd = triInd(~allLostTriads,:);
                % diInd = diInd(~allLostDiads,:);
            end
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
        
        
        if triadMode == 2
            %%find triads
            binCon1 = con + con'; % binary matrix
            binCon2 = permute(binCon1,[1 3 2]); % binary matrix shifted
            binCon3 = permute(binCon1,[3 2 1]); % binary matrix shift
            binConV = repmat(binCon1,[1 1 num]) .* repmat(binCon2,[1 num 1]) .* repmat(binCon3,[num 1 1]);  %3D matrix of secondary connections (Y to X and X to Z)
            binInd = find(binConV>0);
            [tY tX tZ] = ind2sub(size(binConV),binInd);
            triads = [tY tX tZ];
            
            inTriad = sum(binConV,3);
            notTriad = con &~(inTriad>0);
            [eY eX] = find(notTriad);
            
            diads = [eY eX];
            diVert = [eY eX eX];
            triadMode = 1;
        end
        
        
        
        
        calcTime = toc(calcStart);
        disp(sprintf('calculation time = %0.2f sec for %d reps ',calcTime, imageFreq));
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
        
        
        
        
        if ~isempty(diads)
            diVert = [diads diads(:,2)];
        else
            diVert = [];
        end
        
        
        if plotEdges
            plot3([pos(diads(:,1),1) pos(diads(:,2),1)]',...
                [pos(diads(:,1),2) pos(diads(:,2),2)]',...
                [pos(diads(:,1),3) pos(diads(:,2),3)]','color',[1 1 1]);
        end
        
        if plotPatch
            
            
            triadColor =  faceColor(type(triads(:,1)),:);
            colormap(faceColor)
            clear fv
            fv.vertices = pos;
            fv.faces = cat(1,triads,diVert);
            
            fv.EdgeColor = patchEdgeColor;
            fv.LineWidth = 1;
            fv.FaceColor = 'flat';
            fv.FaceVertexCData = type;
            fv.FaceLighting = 'flat';%'gouraud';%'flat';%
            fv.AmbientStrength = .5;%.4;
            fv.DiffuseStrength = .5;
            fv.SpecularStrength = .5;
            fv.SpecularExponent = 1;
            fv.BackFaceLighting = 'unlit';
            fv.FaceAlpha = faceAlpha;
            
            p = patch(fv);
            
            
            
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
%              s =  scatter3(pos(use,1),pos(use,2),pos(use,3),markerSize,colMark(use,:)); 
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
        drawTime = toc(lastImageTime);
        disp(sprintf('draw time = %0.2f sec', drawTime));
        
        if 1;%shouldSave
            
            mnResult.state.pos = pos;
            mnResult.state.vec = vec;
            mnResult.state.type = type;
            mnResult.state.edges = edges;
            mnResult.state.diads = diads;
            mnResult.state.triads = triads;
            mnResult.state.canCon = canCon;
            save(saveName,'mnResult');
            
        end
        
        if shouldWrite
            startWrite = tic;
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
            if 1
                I = imread(pngName);
                I = I(800:2100 , 200:900 ,:);
                imwrite(I,pngName);
                %image(I),
                
                
                pause(.001)
            end
            writeTime = toc(startWrite);
            disp(sprintf('write time = %0.2f sec',writeTime));
        end
        
        disp(sprintf('rep = %d',r))
        disp(sprintf('FPS = %04.1f, reps = %d, maxDisplay = %04.3f',...
            ifRate,itRate,maxDisplay))
        calcStart = tic;
        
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
