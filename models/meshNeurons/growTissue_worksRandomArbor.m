%% Type 0 are reserve nodes


clear all



load('D:\Models\writeMeshNeurons\reserveNodes4.mat');
%load( 'D:\Models\writeMeshNeurons\reserveNodes6.mat'); %tetrahedran
%load('D:\Models\writeMeshNeurons\reserveNodes7.mat'); %three colors
%load('D:\Models\writeMeshNeurons\reserveNodes9.mat'); %three colors with jenky processes
%load('D:\Models\writeMeshNeurons\reserveNodes24.mat'); %mixed 3 big
%load('D:\Models\writeMeshNeurons\reserveNodes25.mat'); %mixed 3 big
%load('D:\Models\writeMeshNeurons\reserveNodes26.mat'); %mixed 3 big
%load('D:\Models\writeMeshNeurons\reserveNodes40.mat'); % two small
%load('D:\Models\writeMeshNeurons\reserveNodes41.mat'); % branched arbor
%load('D:\Models\writeMeshNeurons\reserveNodes50.mat'); % four small balls
%% 
%load('D:\Models\writeMeshNeurons\reserveNodes51.mat'); % three arbors
%load('D:\Models\writeMeshNeurons\reserveNodes52.mat'); % three big arbors
%load('D:\Models\writeMeshNeurons\reserveNodes59.mat'); % four node plane
%load('D:\Models\writeMeshNeurons\reserveNodes60.mat'); % four node line
%load('D:\Models\writeMeshNeurons\reserveNodes61.mat'); % stack of two
load('D:\Models\writeMeshNeurons\reserveNodes63.mat'); % one small (50)
%load('D:\Models\writeMeshNeurons\reserveNodes64.mat'); % one tangled arbor
%load('D:\Models\writeMeshNeurons\reserveNodes76.mat'); % one tangled arbor
%load('D:\Models\writeMeshNeurons\reserveNodes77.mat'); % process Puddle
%load('D:\Models\writeMeshNeurons\reserveNodes78.mat'); % process Puddle
%load('D:\Models\writeMeshNeurons\reserveNodes79.mat'); % four cells grew %cage
%load('D:\Models\writeMeshNeurons\reserveNodes80.mat'); % fouce cells grew arbors (first)



colormap gray(255)
close all
fig2 = figure('position',[1274         633         639         355]);
set(fig2,'visible','off')
%fig = figure('position',[1335          79         543         906]);
%fig = figure('position',[526          56        1391 932]);
fig = figure('position',[        1269          56         648 513]);
% profile clear
% profile on


'Add snap strength and increase for tetrahedrans. add node tagging'
'limit new edges to triads only'
'Grow processes by self avoidance'
'make cell to cell bonds that can be used to stabilize or increase growth'
'need hard limit on edge length'
'homotypic repulsion'

%% record
shouldWrite = 0;
springDir = 'D:\Models\writeMeshNeurons\';
foldTag = 'reserveNodes';
shouldSave = 0;
saveDir = springDir;
saveTag = foldTag;


%% unpack previous parameters


e = mnResult.parameters.environment;
f = mnResult.parameters.forces;
n = mnResult.parameters.nodes;
d = mnResult.parameters.display;
s = mnResult.state;

if isfield(mnResult,'targets')
    t = mnResult.targets;
end



%% alter parameters
n.maxEdges = 24;


e.acc = .5;
e.vKeep = .9;
e.grav = 0.0000;
e.growRate = 2;
e.reps = 100000;
e.onlyMakeTri = 1; %only form edges when it creates a triad
e.Ysize = 10000;
e.Xsize = 10000;
e.Zsize = 10000;
e.checkEdges = 1;
e.checkMove = 1;
e.checkTarg = 1;
e.maxSpeed = n.saltRad * 100;

d.imageFreq = 5;
d.markerSize = 10;
d.targRate = 8;
d.patchEdgeColor = 'none';
d.plotNodes = 0;
d.faceAlpha = .8;

f.bumpDist = n.saltRad * 1;
f.pullDist = n.saltRad * 1;
f.touchDist = n.saltRad * 1.5;
f.snapDist = n.saltRad * 100.5;
f.nodeWallDist = n.saltRad * 0;
f.edgeWallDist = n.saltRad * 2;
f.attract = 0;
f.growForce = .1;

t.targNum = 10;
t.targDrift = 100;
t.lockTip = 1;
t.lockDist = n.saltRad *3;

s.readyCon = s.type>0;
s.readyCon(s.type<1) = -Inf;

%% anchor 

s.pos = s.pos - repmat(mean(s.pos,1),[n.num 1]);
s.pos = s.pos + repmat([e.Xsize e.Ysize e.Zsize],[n.num 1])/2;
s.canMove(rand(n.num,1)<.3) = 0;

for tn = 1:t.targNum
t.targPref{tn} = [1:max(s.type)]; %what types are targeting
end
if 1
    t.target = rand(t.targNum, 3) .* repmat([e.Ysize e.Xsize e.Zsize],[t.targNum 1]);
end


%% Make reserve
if e.checkTarg
    [s e n] = makeReserves(s,e,n,100);
    targType = max(s.type) + 1;
    t.targNodes = find(s.type==0,t.targNum);
    s.pos(t.targNodes,:) = t.target;
    s.type(t.targNodes) = targType;
    s.canMove(t.targNodes) = 1;
end




%% set up constants


e.wall = repmat([e.Ysize e.Xsize e.Zsize],[n.num 1]);


t.canTarget = zeros(n.num, length(t.targPref));
for i = 1:length(t.targPref);
    prefs = t.targPref{i};
    for p = 1:length(prefs);
        t.canTarget(s.type ==prefs(p),i) = 1;
    end
end




numTypes = max(s.type);

if numTypes> size(d.faceColor,1);
    d.faceColor = colormap(hsv(numTypes))* .8;
    d.markerCol = d.faceColor + .2;
end

xAng = 0;

corners = [0 0 0; e.Ysize 0 0; e.Ysize e.Xsize 0; 0 e.Xsize 0];
borders = [1 2; 1 4; 2 3; 3 4];
colSteps = [0:1/100:1]';
bluered = [colSteps colSteps * 0 flipud(colSteps)  ] * .9;
lastImageTime = tic;
lastImageRep = 0;
imNum = 0;
scatter3(1,1,1);
cl = camlight('right');

dest = []; source = [];
maskDirCon = zeros(n.num,n.num);
for y = 1:n.num,for x = 1:n.num,if y<x, maskDirCon(y,x) = 1; end,end,end
s.tooManyMat = s.canCon * 0; %connectivity matrix of nodes having too many connections
s.canCon = repmat(s.type',[n.num 1]) == repmat(s.type,[1 n.num]);
s.canAttract = repmat(s.type',[n.num 1]) == repmat(s.type,[1 n.num]);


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

useTemp = ones(e.reps,1).* e.acc;
plot(useTemp)
calcStart = tic;
triadMode = 1;
e.useTemp = useTemp;

%% Store
mnResult.parameters.environment = e;
mnResult.parameters.forces = f;
mnResult.parameters.nodes = n;
mnResult.parameters.display = d;
mnResult.state = s;
mnResult.targets = t;


foundTarg = 0;
countDown = 10000;


%% run simulation
for r = 1 : e.reps
    
    
    
    
    
    
    if foundTarg
        countDown = countDown -1;
    end
    
    s.readyCon = s.readyCon + 1;
    s.temp = e.useTemp(r);
    s.con = numEdge2Con(n.num,s.edges);

    
        
    
    %% grow
    if e.checkTarg
        t.target = s.pos(t.targNodes,:);
        s.vec(t.targNodes,:) = s.vec(t.targNodes,:) + (rand(length(t.targNodes),3) * t.targDrift) - t.targDrift/2;
        s.vec(t.targNodes,:);
        
        if ~mod(r,e.growRate)
            growthSites = [];
            
            triPos = cat(3,s.pos(s.triads(:,1),:),s.pos(s.triads(:,2),:),s.pos(s.triads(:,3),:));
            triMean = mean(triPos,3);
            
            targetDist = distMat3D(triMean,t.target);
            targetDist2 = distMat3D(s.pos,t.target);
            targetType = s.type(s.triads(:,1));
            
            for tn = 1:size(targetDist,2)
                prefs = t.targPref{tn};
                for p = 1:length(prefs);
                    canTarg = find(targetType == prefs(p));
                    minDistToTarg = min(targetDist(canTarg,tn));
                    if minDistToTarg > (t.lockDist/2)
                        dest = canTarg(find(targetDist(canTarg,tn) == minDistToTarg,1));
                        triNodes = s.triads(dest,:);
                        targetDist2(triNodes(:)) = 0;
                        if ~isempty(dest)
                            newEdges = [];
                            lostEdges = [];
                            %source = find(targetDist2(:,tn) == max(targetDist2(:,tn)),1);
                            source = find(s.type == 0,1);
                            if isempty(source)
                                [s e n] = makeReserves(s,e,n,100);
                                source = find(s.type == 0,1);
                            end
                            growthSites = [growthSites source];
                            
                            s.pos(source,:) = triMean(dest,:);
                            s.type(source) = s.type(triNodes(1));
                            s.vec(source,:) = s.vec(triNodes(1),:);
                            s.canMove(source,:) = 1;%s.canMove(triNodes(1));
                            s.canCon = repmat(s.type',[n.num 1]) == repmat(s.type,[1 n.num]);
                            s.readyCon(source) = -10;
                            
                            
                            if t.lockTip
                                if minDistToTarg < t.lockDist
                                   'bark'
                                   %s.canMove(source,:) = 0; 
                                end
                            end
                            
                            %%push
                            nearNodes = [find(sum(s.con(triNodes,:),1))'; find(sum(s.con(:,triNodes),2))];
                            nearNodes = setdiff(nearNodes,triNodes);
                            
                            if ~isempty(nearNodes)
                                nearPos = s.pos(nearNodes,:);%cat(3,s.pos(nearNodes,:),s.pos(nearNodes,:),s.pos(nearNodes,:));
                                meanNear = mean(nearPos,1);
                                
                                nDif = s.pos(source,:) - meanNear;
                                nSumDif = sum(abs(nDif));
                                nDist = sqrt(sum(nDif.^2));
                                dPush = nDif / nSumDif;
                                pPush = dPush * f.growForce;
                                pPush(isnan(pPush)) = 0;
                                s.vec(source,:) = s.vec(source,:) + pPush;
                                s.pos(source,:) = s.pos(source,:) + (dPush * f.bumpDist/3);
                                s.vec(nearNodes,:) = s.vec(nearNodes,:) - ...
                                    (repmat(pPush,[length(nearNodes) 1])/length(nearNodes));
                                
                            end
                            %% manage edges
                            newEdges = cat(1,newEdges,...
                                [triNodes' [source; source; source]]);
                            newEdges = sort(newEdges,2);
                            
                            breakEdges = sum(s.edges == source,2)>0;
                            lostEdges = cat(1,lostEdges,s.edges(breakEdges,:));
                            s.edges = s.edges(~breakEdges,:);
                            
                            edgeInd = sub2ind([n.num n.num], s.edges(:,1),s.edges(:,2));
                            s.con = zeros(n.num,n.num);
                            s.con(edgeInd) = 1;
                            
                            [allLostTriads allLostDiads] = findLostTriDi(s.triads,s.diads,lostEdges);
                            s.triads = s.triads(~allLostTriads,:);
                            s.diads = s.diads(~allLostDiads,:);
                            
                            [addTri addDi ] = findNewTriads(s.edges,newEdges);
                            s.triads = cat(1,s.triads,addTri);
                            s.diads = cat(1,s.diads,addDi);
                            
                            
                            s.edges = cat(1,s.edges,newEdges);
                            
                            
                        end
                    else
                        
                        foundTarg = 1;
                    end
                    
                    
                end
                
                
            end
            
        end
    end
    %if ~countDown, break, end
    
    

    
    if e.checkEdges | e.checkMove
        %pDif = dimDif(s.pos);
        yDif = s.pos(:,1)-s.pos(:,1)';
        xDif = s.pos(:,2)-s.pos(:,2)';
        zDif = s.pos(:,3)-s.pos(:,3)';
        pDif = cat(3,yDif,xDif,zDif);
        
        sumDif = sum(abs(pDif),3);
        dist = sqrt(sum(pDif.^2,3));
        
        
        
        if 1
            set(fig2,'visible','on')
            set(0,'CurrentFigure',fig2)

            hrange = [0:1:500];
            ckDist = dist(s.type>0,:);
            ckDist = ckDist(:,s.type>0);
            ck = ckDist(ckDist>0);
            h = hist(ck,hrange);
            bar(hrange(1:end-1),h(1:end-1));
            pause(.1)
            set(0,'CurrentFigure',fig)
        end
        
        
        
        
    end
    
    
    
    %% make distance matricies 0.0015 or .005
    
    if e.checkEdges
        
        
        %% salts touch and make s.edges 0.0001
        s.bicon = numEdge2BiCon(n.num,s.edges);
        readyConMat = repmat(s.readyCon>0,[ 1 n.num]) & repmat(s.readyCon'>0,[n.num 1]);
        touchCon = (dist>0) & (dist>f.pullDist) & (dist<=f.touchDist) & ...
            ~s.con & s.maskDirCon & s.canCon & readyConMat;
        
        if n.maxEdges
            maxDist = max(s.bicon .* dist,[],2);
            sumEdge = sum(s.bicon,2);
           % disp(sprintf('max edge number = %d',max(sumEdge)))
            closeEnough = (dist < repmat(maxDist,[1 n.num ]));
            notSaturated = repmat(sumEdge<=n.maxEdges,[1 n.num ]);
            touchCon = touchCon & (closeEnough | notSaturated);
        end
        
        [y x] = find(touchCon>0);
        
        newEdges = [y x];
        newEdges = sort(newEdges,2);
        
        triadMode = 1;
%         if size(newEdges,1)>1000
%             triadMode = 2;
%         end
        
        if triadMode == 1
            if ~e.onlyMakeTri
                
                [addTri addDi] = findNewTriads(s.edges,newEdges);
                s.diads = cat(1,s.diads,addDi);
                
            else
                [addTri addDi makesTriad goodTri] = findNewTriads_trackOld(s.edges,newEdges);
                newEdges = newEdges(makesTriad == 1,:);
                 addTri = addTri(goodTri,:);
            end
            s.triads = cat(1,s.triads,addTri);
        end
        
        s.edges = cat(1,s.edges,newEdges);
        
       
        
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
                edgeInd = sub2ind([n.num n.num],s.edges(:,1),s.edges(:,2));
                edgeDist = dist(edgeInd);
                keepEdges = edgeDist<f.snapDist;
                lostEdges = cat(1,lostEdges,s.edges(~keepEdges,:));
                s.edges = s.edges(keepEdges,:);
            end
            
            %% snap based on edge limit
            if n.maxEdges
                s.bicon = numEdge2BiCon(n.num,s.edges);
                edgeNum = sum(s.bicon,2) ;
                %disp(sprintf('max edge number = %d',max(sumEdge)))
                tooMany = edgeNum > (n.maxEdges);
                s.tooManyMat = repmat(tooMany',[n.num 1]) | repmat(tooMany,[1 n.num]);
              
                clip = find(tooMany);
                allBad = [];
                ditched = [];
                for c = 1 : length(clip)
                    if ~sum(ditched == clip(c));
                    isCon = find(s.bicon(clip(c),:)>0);
                    conDist = dist(clip(c),isCon);
                    [a idx] = sort(conDist,'ascend');
                    ditch = idx(n.maxEdges + 1 : end)';
                    %ditch = idx( end);
                    ditched = cat(1,ditched,ditch);
                    badEdges = [repmat(clip(c),[length(ditch) 1]) isCon(ditch)'];
                    badEdges = sort(badEdges,2);
                    allBad = cat(1,allBad,badEdges);
                    end
                end
                
                badCon = numEdge2Con(n.num,allBad);
                if ~isempty(badCon)
                    s.con = numEdge2Con(n.num,s.edges);
                    goodCon = s.con & ~badCon;
                    [y x] = find(goodCon);
                    s.edges = [y x];
                    lostEdges = cat(1,lostEdges,allBad);
                end
                
            end
            
            
            %% remove effected triads
            if triadMode == 1 %remove triads and diads
                if ~isempty(lostEdges)
                    [allLostTriads allLostDiads] = findLostTriDi(s.triads,s.diads,lostEdges);
                    s.triads = s.triads(~allLostTriads,:);
                    s.diads = s.diads(~allLostDiads,:);
                end
            end
        end
      
        
        
    end
    %% move nodes
    if e.checkMove
        
        s = moveNodesLin1(s,f,e,pDif,sumDif,dist);
    end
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
    
    if (itRate>=d.imageFreq) & (ifRate<=d.targRate) | (r ==1)%~(mod(r,imageFreq))
        
        
        
        
        if triadMode == 2 %find all triads and diads by virtue of
            %%find s.triads
            s.con = numEdge2Con(n.num,s.edges);
            [triads diads] = findVolAllTriads(s.con);
            s.triads = triads;
            s.diads = diads;
            diVert = [diads diads(:,2)];
            %triadMode = 1;
        end
        
        
        calcTime = toc(calcStart);
        disp(sprintf('calculation time = %0.2f sec for %d reps ',calcTime, d.imageFreq));
        lastImageTime = tic;
        lastImageRep = r;
        cla
        clf
        set(gcf,'visible','on')
        
        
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
            %             plot3([s.pos(s.diads(:,1),1) s.pos(s.diads(:,2),1)]',...
            %                 [s.pos(s.diads(:,1),2) s.pos(s.diads(:,2),2)]',...
            %                 [s.pos(s.diads(:,1),3) s.pos(s.diads(:,2),3)]','color',[1 1 1]);
            plot3([s.pos(s.edges(:,1),1) s.pos(s.edges(:,2),1)]',...
                [s.pos(s.edges(:,1),2) s.pos(s.edges(:,2),2)]',...
                [s.pos(s.edges(:,1),3) s.pos(s.edges(:,2),3)]','color',[1 1 1]);
            
            
        end
        
        if d.plotPatch
            
                    
            if sum(s.type==0)
                colormap(cat(1,[0 0 0],d.faceColor))
            else
                colormap(d.faceColor)
            end
            alphaMap = repmat(d.faceAlpha,[size(s.pos,1) 1]);
            clear fv
            fv.vertices = s.pos;
            
%             fv.zdata = s.pos(:,3);
%             fv.xdata = s.pos(:,2);
%             fv.ydata = s.pos(:,1);
            fv.faces = cat(1,s.triads,diVert);
            %fv.colorDataMapping = 'direct';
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
            %fv.EdgeAlpha = 'flat';
            fv.AlphaData = 'direct';%repmat(1,[size(s.triads,1) 1])';
            fv.AlphaDataMapping = 'direct';
            p = patch(fv);
            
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
            for tn = 1:max(s.type)
                use = s.type==tn;
                scatter3(s.pos(use,1),s.pos(use,2),s.pos(use,3),d.markerSize,'o','markeredgecolor','none',...
                    'markerfacecolor',d.markerCol(tn,:));
                %              s =  scatter3(s.pos(use,1),s.pos(use,2),s.pos(use,3),markerSize,colMark(use,:));
                
                
            end
            use = s.type==0;
            scatter3(s.pos(use,1),s.pos(use,2),s.pos(use,3),d.markerSize*3,'o','markeredgecolor','none',...
                'markerfacecolor',[.2 .2 .2]);
            
            if ~isempty(source)
                scatter3(s.pos(growthSites,1),s.pos(growthSites,2),s.pos(growthSites,3),d.markerSize*3,'o','markerEdgeColor','none',...
                    'markerFaceColor','w')
            end
        end
        
        
        
        if ~isempty(t.target)
            scatter3(t.target(:,1),t.target(:,2),t.target(:,3),300,'p','w','filled')
        end
        
        view([camY camX elev])
        set(gca,'CameraViewAngle',7,'projection','perspective')
        xlim([0 e.Xsize]);
        ylim([0 e.Ysize]);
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
            
            mnResult.targets = t;
            mnResult.parameters.nodes = n;
            mnResult.state = s;
            save(saveName,'mnResult');
            
        end
        
        if shouldWrite
            startWrite = tic;
            pngName = sprintf('%srep_%08.0f.png',writeDir,r);
            
            set(gcf,'PaperUnits','points','PaperPosition',[1 1 512 512])
            set(gcf, 'InvertHardCopy', 'off');
            
            print(gcf, pngName, '-dpng','-opengl','-r72')
            
            if 0
                I = imread(pngName);
                %                    I = I(800:2100 , 200:900 ,:);
                I = I( 300: 700,1000:2400,:);
                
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
    %if ~countDown, break, end
    
end


  if shouldSave
            mnResult.environment = e;
            mnResult.targets = t;
            mnResult.parameters.nodes = n;
            mnResult.state = s;
            save(saveName,'mnResult');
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
