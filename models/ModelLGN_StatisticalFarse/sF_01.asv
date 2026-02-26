
clear all

%% Variables
fsize = [100 100 10];
typeNum = [ 3 3 3];

punishHomoBump = .1; % amount from 1 (max) subtracted from growth 

%% Questions
%{
1) should stable potential synapse spontaneously convert to nacent
synapses? A) only Rarely
%}
%% Definitions
%{
Potential synapse - two voxel mutual identifyer that allows for synapse 
where appropriate cell types are touching

Nacent Synapse - site of communication between cells. Nacent synapse will
prevent process retraction, but is more susceptable to elimination and will
have a hard time driving cell to threshold?

%}


%% Fields
iField = zeros(fsize); %field of cell indexes
gField = iField; %field of growth cones
lField = iField; %field of locked voxels
rField = iField; %retraction field
pField = double(iField); %field of potential synapses -voxels with partners ids listed
nField = iField;
R = iField;
G = iField;
B = iField;

colormap gray(256)

startTypePos={[1 1], [1 fsize(1)], [ 1 fsize(1)]};


type(1).con = [2 3];
type(2).con = [1 3];
type(3).con = [1 2];

type(1).ax.post = [2 3];
type(2).ax.post = [];
type(3).ax.post = [2];

type(1).dn.post = [];
type(2).dn.post = [];
type(3).dn.post = [];

type(1).color = [0 1 0];
type(2).color = [0 0 1];
type(3).color = [1 0 0];


%% generate cell properties.
cellNum = 0;

for t = 1:length(typeNum)
    for c = 1:typeNum(t)
        cellNum = cellNum+1;
        typeList(cellNum) = t;
        cell(cellNum).type = t;
        cell(cellNum).color = type(t).color * .6 + rand(1,3)*.4;
        cell(cellNum).maxGrow = 5;
        maxGrowList(cellNum) = cell(cellNum).maxGrow ;
    end
end
lookupType = cat(2,0,typeList);


%% generate cell positions

for c = 1:length(cell)
    t = cell(c).type;
    yRange = startTypePos{t};
    pos = rand(1,3) .* [(yRange(2)-yRange(1)) fsize(2) fsize(3)];
    pos = fix(pos) + [yRange(1) 1 1];
    iField(pos(1),pos(2),pos(3)) = c;
    gField = iField; %growth field
end
    lField = iField;  % lock cell positions


while 1
    
    %% find types
    tField = lookupType(iField+1);
    
    %% add to grow field
    growIDs = iField(gField>0);
    hGrowIDs = hist(growIDs,[1:cellNum]-.5);
    shouldGrowMore = maxGrowList - hGrowIDs;
    makeGrow = find(shouldGrowMore);
    for g = 1:length(makeGrow);
        gInd = find(iField == makeGrow(g));
        gField(gInd(fix(rand * length(gInd))+1)) = 1;
    end
    
    
    %% Spontaneously convert potential synapses to nacent synapses
    
    newNacent = rand(fsize).* double(pField>0) > .9999;
    nField(nField == 0) =  newNacent(nField == 0);
    
    lField = lField + nField;
    
    
    
    %% Grow
    growList = find(gField>0);
    [a reorder] = sort(rand(length(growList),1));
    growList = growList(reorder);
    
    for g = 1:length(growList)
        seen = see6(growList(g),fsize);
        openVox = seen(iField(seen)==0);
        
        if ~isempty(openVox)
            picked = openVox(fix(rand*length(openVox))+1);
            id = iField(growList(g));
            selfType = cell(id).type;
            
            %%Check new possition (filipodial exploration)
            check = see6(picked,fsize);
            foundType= tField(check);
            homo = sum(foundType == selfType);
            
            %% move
            if homo==1
                iField(picked) = id;
                tField(picked) = selfType;
                gField(picked) = 1;
                gField(growList(g)) = 0;
                
                %%for synapse
                partnerType = type(selfType).con;
                couldConnect = foundType*0;
                for pT = 1:length(partnerType)
                    couldConnect = couldConnect + (foundType == partnerType(pT));
                end
                if sum(couldConnect)
                    conList = find(couldConnect>0);
                    conTarg = conList(fix(rand*length(conList))+1);
                    conInd = check(conTarg); %retreive position of connection
                    pField(conInd) = growList(g);
                    pField(growList(g)) = conInd;
                end
                
                
            else
                gField(growList(g)) = gField(growList(g))-punishHomoBump; %self bump reduces growth
                
            end
        end
    end
    
    %% add to retraction field
    lowG = find(gField<0);
    rField(lowG) = 1;
    
    %%Retract
    retList = find(rField>0);
    [a reorder] = sort(rand(length(retList),1));
    retList = retList(reorder);
    
    for g = 1:length(retList)
        id = iField(retList(g));
        seen = see6(retList(g),fsize);
        selfVox = seen(iField(seen)==id);
        
        if length(selfVox) == 1
            
            rField(retList(g)) = 0; %clear retraction field
            iField(retList(g)) = 0; %clear id field
            tField(retList(g)) = 0; %clear type field
            gField(retList(g)) = 0;
            
            if pField(retList(g))>0; % if site has potential synapse
                pField(pField(retList(g))) = 0; %delete other half of nacent synapse
                pField(retList(g)) = 0; % delete potential synapse
            end
            
            if ~lField(selfVox) % if voxel is not locked
                rField(selfVox) = 1; % new position of retraction bulb
            end
        else
            rField(retList(g)) = 0;
        end
        
    end
    
    
    %% paint result
    colorList = cat(1,[0 0 0],cell.color)*256; % get colors
    R(:) = colorList(iField+1,1);
    G(:) = colorList(iField+1,2);
    B(:) = colorList(iField+1,3);
    C = cat(3,sum(R,3),sum(G,3),sum(B,3))*.5;
    C2 = C*0;
    C2(:,:,3) = sum(pField>0,3)*100;
    C2(:,:,1) = sum(nField>0,3)*300; %show nacent synapses
    deSat = repmat(sum(iField,3),[1 1 3]);
    subplot(1,2,1)
    image(uint8(C )),pause(.01)
    subplot(1,2,2)
    image(uint8(C2))
end

%% show resulting cells
for i = 1:cellNum
    for z = 1:fsize(3);
        image((iField(:,:,z) == i)*1000),pause
    end
end
%%
for i = 1:cellNum
        image(sum(iField == i,3)*50),pause
end

disp('simulation finished')



