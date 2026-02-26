%% Type 0 are reserve nodes


clear all



load('D:\Models\writeMeshNeurons\reserveNodes4.mat');
load( 'D:\Models\writeMeshNeurons\reserveNodes6.mat'); %tetrahedran
%load('D:\Models\writeMeshNeurons\reserveNodes7.mat'); %three colors
%load('D:\Models\writeMeshNeurons\reserveNodes9.mat'); %three colors with jenky processes
%load('D:\Models\writeMeshNeurons\reserveNodes24.mat'); %mixed 3 big
%load('D:\Models\writeMeshNeurons\reserveNodes25.mat'); %mixed 3 big
%load('D:\Models\writeMeshNeurons\reserveNodes26.mat'); %mixed 3 big
%load('D:\Models\writeMeshNeurons\reserveNodes40.mat'); % two small
%load('D:\Models\writeMeshNeurons\reserveNodes41.mat'); % branched arbor
%load('D:\Models\writeMeshNeurons\reserveNodes50.mat'); % four small balls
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
%load('D:\Models\writeMeshNeurons\reserveNodes82.mat'); % first lin
%load('D:\Models\writeMeshNeurons\reserveNodes83.mat'); % first lin
%load('D:\Models\writeMeshNeurons\reserveNodes84.mat'); % first lin
%load('D:\Models\writeMeshNeurons\reserveNodes85.mat'); % first lin
%load('D:\Models\writeMeshNeurons\reserveNodes88.mat'); % jagged space fill cell nice terminals
%load('D:\Models\writeMeshNeurons\reserveNodes91.mat'); % pyramidal
load('D:\Models\writeMeshNeurons\reserveNodes94.mat'); % one 5800 node cell


colormap gray(255)
close all
fig2 = figure('position',[1274         633         639         355]);
set(fig2,'visible','off')
%fig = figure('position',[1335          79         543         906]);
%fig =%% figure('position',[526          56        1391 932]);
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

Fsize = 10000;
e.acc = 2;
e.vKeep = .9;
e.grav = 0.0000;
e.growRate = 2;
e.reps = 10000;
e.onlyMakeTri = 1; %only form edges when it creates a triad
e.Ysize = Fsize;
e.Xsize = Fsize;
e.Zsize = Fsize;
e.checkEdges = 1;
e.checkMove = 1;
e.checkTarg = 1;
e.checkHomrep = 1;
e.maxSpeed = n.saltRad * 100;

d.imageFreq = 1;
d.markerSize = 10;
d.targRate = 8;
d.patchEdgeColor = 'none';
d.plotNodes = 0;
d.plotTargs = 0;
d.plotGrowth = 0;
d.faceAlpha = .7;
d.showOriginColor = 0;
d.originColor = [1 1 1; 1 .2 0; 0 1 1];
d.faceColor = [1 0 .3];

n.saltRad = 100;
f.bumpDist = n.saltRad * 1;
f.pullDist = n.saltRad * 1;
f.touchDist = n.saltRad * 1.5;
f.snapDist = n.saltRad * 100.5;
f.nodeWallDist = n.saltRad * 0;
f.edgeWallDist = n.saltRad * 3;
f.attract = 0;
f.growForce = 5;

t.targNum = 100;
t.homRepNum = 6;
t.homType = [1:max(s.type)];
t.targDrift = 50;
t.maxTargDist = n.saltRad *20;
t.lockTip = 1;
t.lockDist = n.saltRad *3;
t.homTime = 1:100;
t.targTime = 100:2000;


s.readyCon = s.type>0;
s.readyCon(s.type<1) = -Inf;

%% anchor

if ~isfield(s,'num');s.num = n.num;end
if ~isfield(s,'origin'); s.origin = double(s.type>0); end

s.pos = s.pos - repmat(mean(s.pos,1),[s.num 1]);
s.pos = s.pos + repmat([e.Xsize e.Ysize e.Zsize],[s.num 1])/2;
%s.canMove(rand(s.num,1)<.3) = 0;
s.canMove(1) = 0;

for tn = 1:t.targNum
    t.targPref{tn} = [1:max(s.type)]; %what types are targeting
end
if 1
    t.target = rand(t.targNum, 3) .* repmat([e.Ysize e.Xsize e.Zsize],[t.targNum 1]);
end

isSurf = tetIsSurf(s);
surfNodes = s.triads(isSurf,:);
surfNodes = surfNodes(:);
ct = 0;
for hr = 1:t.homRepNum
    for tr = t.homType
        pickNodes = intersect(surfNodes,find(s.type==tr));
        ct = ct + 1;
        if isempty(pickNodes)
            'no surf'
            pickNodes = find(s.type==tr);
        end
        targNode = pickNodes(ceil(rand*length(pickNodes)));
        t.homReps(ct)  = targNode;
        t.homPref{ct} = find(s.type==s.type(targNode));
        t.homOn(ct) = 1;
    end
end



%% Make reserve
if 1;%e.checkTarg
    [s e n] = makeReserves(s,e,n,100);
    targType = max(s.type) + 1;
    t.targNodes = find(s.type==0,t.targNum);
    s.pos(t.targNodes,:) = t.target;
    s.type(t.targNodes) = targType;
    s.canMove(t.targNodes) = 1;
end



%% set up constants
s.wall = repmat([e.Ysize e.Xsize e.Zsize],[s.num 1]);
if isfield(t,'targPref')
    t.canTarget = zeros(s.num, length(t.targPref));
    for i = 1:length(t.targPref);
        prefs = t.targPref{i};
        for p = 1:length(prefs);
            t.canTarget(s.type ==prefs(p),i) = 1;
        end
    end
end

numTypes = max(s.type);
if numTypes> size(d.faceColor,1);
    d.faceColor = colormap(hsv(numTypes))* .8;
    d.markerCol = d.faceColor + .2;
end

d.originColor = [1 1 1; 1 .2 0; 0 1 1];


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
maskDirCon = zeros(s.num,s.num);
for y = 1:s.num,for x = 1:s.num,if y<x, maskDirCon(y,x) = 1; end,end,end
s.tooManyMat = s.canCon * 0; %connectivity matrix of nodes having too many connections
s.canCon = repmat(s.type',[s.num 1]) == repmat(s.type,[1 s.num]);
s.canAttract = repmat(s.type',[s.num 1]) == repmat(s.type,[1 s.num]);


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
    growthSites = [];


%% run simulation
for r = 1 : e.reps
    
    
    
    if foundTarg
        countDown = countDown -1;
    end
    
    s.readyCon = s.readyCon + 1;
    s.temp = e.useTemp(r);
    s.con = numEdge2Con(s.num,s.edges);
    
    %% homotypic repulsion
    
    
    if e.checkHomrep & sum(t.homTime==r)
        if ~mod(r,e.growRate)
            for h = 1:length(t.homReps)
                if t.homOn(h);
                    homNode = t.homReps(h);
                    homTri = find(sum(s.triads == homNode,2)>0);
                    
                    homMean = mean(cat(3,s.pos(s.triads(homTri,1),:),...
                        s.pos(s.triads(homTri,2),:),s.pos(s.triads(homTri,3),:)),3);
                    %dest = find(s.pos(:,3) == max(s.pos(:,3)));
                    yDif = s.pos( t.homPref{h},1)-homMean(:,1)';
                    xDif = s.pos(t.homPref{h},2)-homMean(:,2)';
                    zDif = s.pos(t.homPref{h},3)-homMean(:,3)';
                    pDif = cat(3,yDif,xDif,zDif);
                    sumDif = sum(abs(pDif),3);
                    dist = sqrt(sum(pDif.^2,3));
                    homRepDist = 1;
                    repForce =  1./(1+(dist/homRepDist).^2);
                    sumForce = sum(repForce,1);
                    bestTri = find(sumForce == min(sumForce),1);
                    dest = homTri(bestTri);
                    if ~isempty(dest)
                        [s source] = growTriad(dest,s,e,n,f);
                        s.origin(source) = 2;
                        growthSites = [growthSites source];
                        t.homReps(h) = source;
                        
                        tooLow = sum((s.pos(source,:)<1),2) ;
                        tooHigh = sum((s.pos(source,:)>s.wall(source,:)),2);
                        if tooLow | tooHigh
                            s.canMove(source) = 0;
                            t.homOn(h) = 0;
                        end
                    end
                end
                
            end
            
        end
    end
    
    
    %% growth by node targeting
    
    if sum(t.homOn)==0
        e.checkTarg = 1;
    end
    if e.checkTarg & sum(t.targTime==r)
        t.target = s.pos(t.targNodes,:);
        s.vec(t.targNodes,:) = s.vec(t.targNodes,:) + (rand(length(t.targNodes),3) * t.targDrift) - t.targDrift/2;
        s.vec(t.targNodes,:);
        
        if ~mod(r,e.growRate)
            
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
                    if (minDistToTarg > (t.lockDist/2)) & (minDistToTarg <= t.maxTargDist)
                        dest = canTarg(find(targetDist(canTarg,tn) == minDistToTarg,1));
                        if ~isempty(dest)
                            [s source] = growTriad(dest,s,e,n,f);
                            s.origin(source) = 3;
                            growthSites = [growthSites source];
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
        
        if 0
            tic
            yDif = s.pos(:,1)-s.pos(:,1)';
            xDif = s.pos(:,2)-s.pos(:,2)';
            zDif = s.pos(:,3)-s.pos(:,3)';
            pDif = cat(3,yDif,xDif,zDif);
            
            sumDif = sum(abs(pDif),3);
            dist = sqrt(sum(pDif.^2,3));
            
            proxDist = f.touchDist * 3;
            [y x] = find(dist<=proxDist);
            s.prox = [y x];
            s.proxDist = dist(dist<=proxDist);
            toc
        else
            tic
            cr = f.bumpDist*5;
            dist = blockProx(s.pos,cr);
%             [y x] = find(dist<=cr);
                        [y x] = find((dist<=cr) & (dist>0));

            s.prox = [y x];
            toc
        end
        
        %         if 1
        %             set(fig2,'visible','on')
        %             set(0,'CurrentFigure',fig2)
        %
%             hrange = [0:1:500];
%             ckDist = dist(s.type>0,:);
%             ckDist = ckDist(:,s.type>0);
%             ck = ckDist(ckDist>0);
%             h = hist(ck,hrange);
%             bar(hrange(1:end-1),h(1:end-1));
%             pause(.1)
%             set(0,'CurrentFigure',fig)
%         end
        
        
        
        
    end
    
    
    
    %% make distance matricies 0.0015 or .005
    
    if e.checkEdges
        
        
        %% salts touch and make s.edges 0.0001
        s.bicon = numEdge2BiCon(s.num,s.edges);
        readyConMat = repmat(s.readyCon>0,[ 1 s.num]) & repmat(s.readyCon'>0,[s.num 1]);
        touchCon = (dist>0) & (dist>f.pullDist) & (dist<=f.touchDist) & ...
            ~s.con & s.maskDirCon & s.canCon & readyConMat;
        
        if n.maxEdges
            maxDist = max(s.bicon .* dist,[],2);
            sumEdge = sum(s.bicon,2);
            % disp(sprintf('max edge number = %d',max(sumEdge)))
            closeEnough = (dist < repmat(maxDist,[1 s.num ]));
            notSaturated = repmat(sumEdge<=n.maxEdges,[1 s.num ]);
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
                edgeInd = sub2ind([s.num s.num],s.edges(:,1),s.edges(:,2));
                edgeDist = dist(edgeInd);
                keepEdges = edgeDist<f.snapDist;
                lostEdges = cat(1,lostEdges,s.edges(~keepEdges,:));
                s.edges = s.edges(keepEdges,:);
            end
            
            %% snap based on edge limit
            if n.maxEdges
                s.bicon = numEdge2BiCon(s.num,s.edges);
                edgeNum = sum(s.bicon,2) ;
                %disp(sprintf('max edge number = %d',max(sumEdge)))
                tooMany = edgeNum > (n.maxEdges);
                s.tooManyMat = repmat(tooMany',[s.num 1]) | repmat(tooMany,[1 s.num]);
                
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
                
                badCon = numEdge2Con(s.num,allBad);
                if ~isempty(badCon)
                    s.con = numEdge2Con(s.num,s.edges);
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
         
        %%Move nodes
        s = moveNodesLin3(s,f,e);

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
            s.con = numEdge2Con(s.num,s.edges);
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
            
            if d.showOriginColor
                
                vertColInd = s.origin;
                colMap = d.originColor;
            else
                vertColInd = s.type;
                colMap = d.faceColor;
            end
            colormap(colMap)
            %             if sum(vertColInd==0)
            %                 colormap(cat(1,[0 0 0],colMap))
            %             else
            %                 colormap(colMap)
            %             end
            alphaMap = repmat(d.faceAlpha,[size(s.pos,1) 1]);
            clear fv
            fv.vertices = s.pos;
            fv.faces = cat(1,s.triads,diVert);
            fv.CDataMapping = 'direct';
            fv.EdgeColor = d.patchEdgeColor;
            fv.LineWidth = 1;
            fv.FaceColor = 'flat';
            fv.FaceVertexCData = vertColInd;
            fv.FaceLighting = 'flat';%'gouraud';%'flat';%
            fv.AmbientStrength = .5;%.4;
            fv.DiffuseStrength = .5;
            fv.SpecularStrength = .5;
            fv.SpecularExponent = 1;
            fv.BackFaceLighting = 'unlit';
            fv.FaceAlpha = d.faceAlpha;
            fv.EdgeAlpha = d.faceAlpha/3;
            fv.AlphaData = 'direct';%repmat(1,[size(s.triads,1) 1])';
            fv.AlphaDataMapping = 'direct';
            
            p = patch(fv);
            
            
%             fv.FaceAlpha = d.faceAlpha;
%             isSurf = tetIsSurf(s);
%             fv.faces = s.triads(isSurf,:);
%             p = patch(fv);
            %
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
            
            
        end
        
        if d.plotGrowth
            if ~isempty(growthSites)
                scatter3(s.pos(growthSites,1),s.pos(growthSites,2),s.pos(growthSites,3),d.markerSize*3,'o','markerEdgeColor','none',...
                    'markerFaceColor','w')
            end
        end
        growthSites = [];

        if d.plotTargs
            
            if ~isempty(t.target)
                scatter3(t.target(:,1),t.target(:,2),t.target(:,3),50,'p','w','filled')
            end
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
            
            
            
            
            mnResult.parameters.environment = e;
            mnResult.parameters.nodes = n;
            mnResult.parameters.display = d;
            mnResult.targets = t;
            mnResult.state = s;
            save(saveName,'mnResult');
            saveName
            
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
    
    
    
    
    
    mnResult.parameters.environment = e;
    mnResult.parameters.nodes = n;
    mnResult.parameters.display = d;
    mnResult.targets = t;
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
