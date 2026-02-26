%% Type 1 are reserve nodes


clear all
colormap gray(255)
close gcf
fig = figure('position',[1335          79         543         906]);
% profile clear
% profile on

'Add snap strength and increase for tetrahedrans. add node tagging.  Add hard limits'

%% define particles
n.num = 100;
n.numType = 1;
n.saltRad = 100;
n.maxEdges = 0;

%% record
shouldWrite = 0;
springDir = 'D:\Models\writeMeshNeurons\';
foldTag = 'reserveNodes';
shouldSave = 0;
saveDir = springDir;
saveTag = foldTag;

%% environmental forces
e.fK = 1; %scale all forces
e.wallBounce = 1;
e.acc = e.fK * .3;
e.grav = e.fK * .01;

%% edge variables
e.edgeSlow = 0;
s.edges = [];%[1 2; 1 3; 1 4; 2 3 ; 2 4; 3 4];

%% dampenings
e.vKeep = .99;

%% salt forces
f.bump = e.fK * .5;
f.pull = e.fK * .1;
f.bumpDist = n.saltRad * 1;
f.pullDist = n.saltRad * 1;
f.touchDist = n.saltRad * 1.5;
f.snapDist = n.saltRad * 1.5;
f.nodeWallDist = n.saltRad * 0;
f.edgeWallDist = n.saltRad * 0;

%% Field effects
f.repulse = e.fK * 0;
f.attract = e.fK * .01;
f.repDist = n.saltRad;
f.attDist = n.saltRad;

%% environment
e.fsize = 1000;
e.tempCycle = 1000;

%% render
d.imageFreq = 5;
d.spinStep =  .01;
d.targRate = 64;
d.markerCol = [1 1 0; 0 1 1];
d.patchEdgeColor = [1 1 1];%[.3 .4 .5];%'none';
d.markerSize = 20;
d.faceColor = [.6 0 .2; 0 .3 .8];
d.faceAlpha = 0.5;
d.plotEdges = 0;
d.plotNodes = 1;
d.plotPatch = 1;
d.patchEdges = 0;
d.triadMode = 1;


%% Events
eventTime = 00;

%% set up constants
e.reps = e.tempCycle*20;
e.maxSpeed = 100000000;
s.type = ceil([1:n.num]' * n.numType/n.num);
s.num = n.num;

if n.numType> size(d.faceColor,1);
    d.faceColor = colormap(hsv(n.numType))* .8;
    d.markerCol = d.faceColor + .2;
end

e.Ysize = e.fsize;
e.Xsize = e.fsize;
e.Zsize = e.fsize *3;
e.wall = repmat([e.Ysize e.Xsize e.Zsize],[n.num 1]);
%%vol = zeros(Ysize,Xsize,Zsize);
if 0 %random distribuition throughout
    s.pos = rand(n.num,3) .* repmat([e.Ysize e.Xsize e.Zsize],[n.num 1]);
elseif 0 %random distribuiton in bottom half
    s.pos = randn(n.num,3) + repmat([e.Ysize/2 e.Xsize/2 e.Zsize/2],[n.num 1]);
elseif 0 %random distribuiton in bottom half
    s.pos = rand(n.num,3) .* repmat([e.Ysize e.Xsize e.Zsize/2],[n.num 1]);
elseif 0 % random possiont 
    s.pos = rand(n.num,3) .* repmat([e.Ysize e.Xsize e.Zsize *1/4],[n.num 1]) ...
        + repmat([0 0 e.Zsize*0/4],[n.num 1]);
elseif 0 % flat on floor
    s.pos = rand(n.num,3) .* repmat([e.Ysize e.Xsize e.Zsize],[n.num 1]);
    s.pos(:,3) = 1;
elseif 0
    s.pos = rand(n.num,3) .* repmat([e.Ysize e.Xsize e.Zsize *1/4],[n.num 1]);
    s.pos(:,1) = (rand(n.num,1) * e.Ysize/max(s.type)) +  (s.type -1)* e.Ysize/max(s.type);
elseif 1 %stack
    s.pos = rand(n.num,3) .* repmat([e.Ysize  e.Xsize    e.Zsize / n.numType],[n.num 1]);
    s.pos(:,3) = (rand(n.num,1) * e.Zsize/max(s.type)) +  (s.type -1)* e.Zsize/max(s.type);

end

s.vec = rand(n.num,3)*e.acc-e.acc/2 * 0;
s.canMove = s.type>0;
s.diads = [];
s.triads = [];

xAng = 0;

d.colMark = repmat(d.markerCol(1,:),[n.num 1]);
corners = [0 0 0; e.Ysize 0 0; e.Ysize e.Xsize 0; 0 e.Xsize 0];
borders = [1 2; 1 4; 2 3; 3 4];
colSteps = [0:1/100:1]';
bluered = [colSteps colSteps * 0 flipud(colSteps)  ] * .9;
lastImageTime = tic;
lastImageRep = 0;
imNum = 0;
scatter3(1,1,1);
cl = camlight('right');


s.maskDirCon = zeros(n.num,n.num);
for y = 1:n.num,for x = 1:n.num,if y<x, s.maskDirCon(y,x) = 1; end,end,end

s.canCon = repmat(s.type',[n.num 1]) == repmat(s.type,[1 n.num]);
s.canAttract = repmat(s.type',[n.num 1]) == repmat(s.type,[1 n.num]);
s.tooManyMat = s.canCon * 0; %connectivity matrix of nodes having too many connections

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

useTemp = sin(([1:e.reps]/e.tempCycle*pi)+pi/2);
useTemp = 1-abs(useTemp);
useTemp = useTemp.^1;
useTemp = useTemp*e.acc;
shortTemp = ((sin(([1:e.reps]/e.tempCycle*pi*30))))* e.acc* 0;
useTemp = useTemp+shortTemp;
useTemp = useTemp * .7 + e.acc * .3;


useTemp(useTemp>e.acc)=e.acc;
useTemp(useTemp<0) = 0;
plot(useTemp)
calcStart = tic;


e.useTemp = useTemp;

%% Store
mnResult.parameters.environment = e;
mnResult.parameters.forces = f;
mnResult.parameters.nodes = n;
mnResult.parameters.display = d;
mnResult.state = s;




%% run simulation
for r = 1 : e.reps
 tic
    s.temp = e.useTemp(r);
    num = n.num;
    
    if r == eventTime
        s.type(s.pos(:,3)<mean(s.pos(:,3))) = 1;
    end
   
    if n.maxEdges
        histE = hist(s.edges(:),1:n.num);
        tooMany = histE > (n.maxEdges);
        edgeNum = histE(s.edges) - n.maxEdges;
        edgeNum(edgeNum<0) = 0;
        dangerEdge = sum(edgeNum,2);
        tooManyMat = repmat(tooMany,[n.num 1]) | repmat(tooMany',[1 n.num]);
    end
    
    
    %% Make connectivity graph .001
    
    if ~isempty(s.edges)
        edgeInd = sub2ind([n.num n.num], s.edges(:,1),s.edges(:,2));
    else
        edgeInd = [];
    end
    s.con = zeros(n.num,n.num);
    s.con(edgeInd) = 1;
    
    
    %% make distance matricies 0.0015 or .005
    pDif = dimDif(s.pos);
    sumDif = sum(abs(pDif),3);
    dist = sqrt(sum(pDif.^2,3));
  
        
    %% salts touch and make s.edges 0.0001
    
    touchCon = (dist>0) & (dist>f.pullDist) & (dist<=f.touchDist) & ~s.tooManyMat & ...
        ~s.con & s.maskDirCon & s.canCon;
    [y x] = find(touchCon>0);
    
    newEdges = [y x];
    newEdges = sort(newEdges,2);
    s.edges = cat(1,s.edges,newEdges);
    
    if size(newEdges,1)>1000
        triadMode = 2;
    end
    triadMode = 1;
  
    if triadMode == 1
        [addTri addDi] = findNewTriads(s.edges,newEdges);
        s.triads = cat(1,s.triads,addTri);
        s.diads = cat(1,s.diads,addDi);
    end
   
    %% Edge elimination 0.00005
    lostEdges = [];
    if ~isempty(s.edges)
        %%stocastic edge loss based on length and number of s.edges
        if 0
            edgeLength = sqrt((s.pos(s.edges(:,1),1)-s.pos(s.edges(:,2),1)).^2 + (s.pos(s.edges(:,1),2)-s.pos(s.edges(:,2),2)).^2 ...
                + (s.pos(s.edges(:,1),3)-s.pos(s.edges(:,2),3)).^2);
            dangerLength = (edgeLength-pullDist) / (snapDist - pullDist);
            dangerLength(dangerLength<0) = 0;
            risk = (dangerEdge .* dangerLength).^2 > rand(size(dangerEdge));
            s.edges = s.edges(~risk,:);
            lostEdges = cat(1,lostEdges,s.edges(risk,:));
        end
        
        
        %%snap based on snap distance
        if ~isempty(s.edges)
            edgeInd = sub2ind([num num],s.edges(:,1),s.edges(:,2));
            edgeDist = dist(edgeInd);
            keepEdges = edgeDist<f.snapDist;
            lostEdges = cat(1,lostEdges,s.edges(~keepEdges,:));
            s.edges = s.edges(keepEdges,:);
        end
        
        if triadMode == 1 %remove triads and diads
            if ~isempty(lostEdges)
                [allLostTriads allLostDiads] = findLostTriDi(s.triads,s.diads,lostEdges);
                s.triads = s.triads(~allLostTriads,:);
                s.diads = s.diads(~allLostDiads,:);
            end
        end
    end
   
    %% move nodes
    s.bicon = numEdge2BiCon(s.num,s.edges);
    s = moveNodesLin1(s,f,e,pDif,sumDif,dist);
    % s = moveNodesLin1(s,f,e);

    %% show 0.05
    
    ifRate =  1/toc(lastImageTime);
    itRate = (r-lastImageRep);
    if itRate>=d.imageFreq
        while ifRate>d.targRate
            pause(.01)
            ifRate =  1/toc(lastImageTime);
        end
    end
    
    if (itRate>=d.imageFreq) & (ifRate<=d.targRate) %~(mod(r,imageFreq))
        
        
        if triadMode == 2 %find all triads and diads by virtue of
            %%find s.triads
            [triads diads] = findVolAllTriads(s.con);
            s.triads = triads;
            s.diads = diads;
            diVert = [diads diads(:,2)];
            triadMode = 1;
        end
        
        
        calcTime = toc(calcStart);
        disp(sprintf('calculation time = %0.2f sec for %d reps ',calcTime, d.imageFreq));
        lastImageTime = tic;
        lastImageRep = r;
        clf %cla
        set(gcf,'visible','on')
        tic
        
        %% set up view
        xAng = xAng + d.spinStep;
        %view(xAng,15)
        camY = sin(xAng);
        camX = cos(xAng);
        elev = .1;
        
        %% 3D surface
        cl = camlight(xAng+45,180);
        
        if ~isempty(s.diads)
            diVert = [s.diads s.diads(:,2)];
        else
            diVert = [];
        end
        
        
        if d.plotEdges
            plot3([s.pos(s.diads(:,1),1) s.pos(s.diads(:,2),1)]',...
                [s.pos(s.diads(:,1),2) s.pos(s.diads(:,2),2)]',...
                [s.pos(s.diads(:,1),3) s.pos(s.diads(:,2),3)]','color',[1 1 1]);
        end
        
        if d.plotPatch
            
            if ~isempty(s.triads)
                triadColor =  d.faceColor(s.type(s.triads(:,1)),:);
            else
                triadColor = [0 0 0];
            end
            colormap(d.faceColor)
            clear fv
            fv.vertices = s.pos;
            fv.faces = cat(1,s.triads,diVert);
            
            fv.EdgeColor = d.patchEdgeColor;
            fv.LineWidth = 1;
            fv.FaceColor = 'flat';
            fv.FaceVertexCData = s.type;
            fv.FaceLighting = 'flat';%'gouraud';%'flat';%
            fv.AmbientStrength = .5;%.4;
            fv.DiffuseStrength = .5;
            fv.SpecularStrength = .5;
            fv.SpecularExponent = 1;
            fv.BackFaceLighting = 'unlit';
            fv.FaceAlpha = d.faceAlpha;
            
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
        tempCol = bluered(ceil(s.temp*99/e.acc+1),:);
        plot3([corners(borders(:,1),1) corners(borders(:,2),1)]',...
            [corners(borders(:,1),2) corners(borders(:,2),2)]',...
            [corners(borders(:,1),3) corners(borders(:,2),3)]','color',...
            tempCol,'linewidth',2);
        hold on
        imNum = imNum + 1;
        
        %         if plotEdges
        %         plot3([s.pos(s.edges(:,1),1) s.pos(s.edges(:,2),1)]',...
        %             [s.pos(s.edges(:,1),2) s.pos(s.edges(:,2),2)]',...
        %             [s.pos(s.edges(:,1),3) s.pos(s.edges(:,2),3)]','color',[1 1 1]);
        %         end
        
        if d.plotNodes
            for t = 1:max(s.type)
                use = s.type==t;
                scatter3(s.pos(use,1),s.pos(use,2),s.pos(use,3),d.markerSize,'o','markeredgecolor','none',...
                    'markerfacecolor',d.markerCol(t,:));
                %              s =  scatter3(s.pos(use,1),s.pos(use,2),s.pos(use,3),markerSize,colMark(use,:));
            end
            use = s.type == 0;
             scatter3(s.pos(use,1),s.pos(use,2),s.pos(use,3),d.markerSize*3,'o','markeredgecolor','none',...
                    'markerfacecolor',[1 1 1]);
            
        end
        
        
        view([camY camX elev])
        set(gca,'CameraViewAngle',7,'projection','perspective')
        xlim([0 e.Ysize]);
        ylim([0 e.Xsize]);
        zlim([0 e.Zsize]);
        daspect([1 1 1]);
        axis off
        grid off
        set(gcf,'color',[0 0 0])
        
        
        pause(.0001)
        hold off
        
        maxDisplay =  1/toc(lastImageTime);
        drawTime = toc(lastImageTime);
        disp(sprintf('draw time = %0.2f sec', drawTime));
        
        if shouldSave
            startSaveTime = tic;
            mnResult.state = s;
            save(saveName,'mnResult');
            saveTime = toc(startSaveTime);
            disp(sprintf('save time = %0.2fsec',saveTime));
        end
        
        if shouldWrite
            startWrite = tic;
            pngName = sprintf('%srep_%08.0f.png',writeDir,r);
            
            set(gcf,'PaperUnits','points','PaperPosition',[1 1 1024 1024])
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
            if 0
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




   if shouldSave
            startSaveTime = tic;
            mnResult.state = s;
            save(saveName,'mnResult');
            saveTime = toc(startSaveTime);
            disp(sprintf('save time = %0.2fsec',saveTime));
            saveName
        end
%{

 %%remove redundant s.edges
    if ~isempty(s.edges)
        size(s.edges,1)
        s.edges = sort(s.edges,2);
        eInd = sub2ind([num num],s.edges(:,1),s.edges(:,2));
        ueInd = unique(eInd);
        [e1 e2] = ind2sub([num num],ueInd);
        s.edges = [e1 e2];
        size(s.edges,1)

    end


%}
