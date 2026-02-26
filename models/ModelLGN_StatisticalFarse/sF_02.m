
clear all

%% Variables
fsize = [50 50 3];
typeNum = [ 5 5 5];

punishHomoBump = .111; % amount from 1 (max) subtracted from growth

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
%% Behaviors
%{
Retraction - Tip retracts when trapped or when bumps self type too many
times. Retraction is blocked by branch points and synapses. 

Extension - Each cell gets fixed number of growth points at any given time.
Growth is a random walk that is blocked by proximity to self type. 

Synapse formation - 
%}

%% Fields
iField = zeros(fsize); %field of cell indexes
gField = iField; %field of growth cones
lField = iField; %field of locked voxels
rField = iField; %retraction field
pField = double(iField); %field of potential synapses -voxels with partners ids listed
nField = iField; %nacent synapses
sField = iField; % synapses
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
    newNacent = find((rand(fsize).* double(pField>0)) > .9999);
    nField(newNacent) =  1;
    nField(pField(newNacent)) = 1;
    
    %% Spontaneously eliminate nacent synapses
    noNacent = find((rand(fsize).* double(nField>0)) > .9999);
    nField(noNacent) =  0;
    nField(pField(noNacent)) = 0;
    
    %% Grow
    growList = find(gField>0);
    [a reorder] = sort(rand(length(growList),1));
    growList = growList(reorder);
    
     if sum((gField(growList)<=0))
        pause
     end
    trackG = growList*0;
    for g = 1:length(growList)
        seen = see6(growList(g),fsize);
        openVox = seen(iField(seen)==0);
        
        if ~isempty(openVox)
            picked = openVox(fix(rand*length(openVox))+1); %potential new position
            id = iField(growList(g));
            selfType = cell(id).type;
            
            %%Check new possition (filipodial exploration)
            check = see6(picked,fsize);
            foundType= tField(check);
            homo = sum(foundType == selfType);
            
            %% move
            if homo==1
                %execute move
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
                    if ~pField(conInd)
                        
                        %%Make potential synapse
                        pField(conInd) = picked;
                        pField(picked) = conInd;
                        
                    end
                    
                end
                
                
            else
                newGrowVal = gField(growList(g))-(punishHomoBump * 2 * rand);
               gField(growList(g)) = newGrowVal; %self bump reduces growth
                
            end
        else % if no open position
          gField(growList(g)) = gField(growList(g))-(punishHomoBump * 2 * rand); % eleimate trapped growth cone. 
        end
    end
    
    
    %% RETRACT
    lowG = find(gField<0);
    if ~isempty(lowG)
        %pause
    end
    gField(lowG) = 0;
    rField(lowG) = 1;
    
    %%Retract
    retList = find(rField>0);
    [a reorder] = sort(rand(length(retList),1));
    retList = retList(reorder);
    %retList = [];
    
    for g = 1:length(retList)
        clearVox = retList(g);
        id = iField(clearVox);
        seen = see6(clearVox,fsize);
        selfVox = seen(iField(seen)==id);
        rField(clearVox) = 0; %clear retraction field
        gField(clearVox) = 0; %clear grow field

        if length(selfVox) == 1 %if you are a terminal (only see one vox)
            if sField(clearVox)<1 %if there is no synapse
                if ~lField(selfVox) % if voxel is not locked

                    iField(clearVox) = 0; %clear id field
                    tField(clearVox) = 0; %clear type field
                    rField(selfVox) = 1; % new position of retraction bulb
                    
                    if pField(clearVox)>0; % if site has potential synapse
                        conTo = pField(clearVox); % get the connected
                        nField(clearVox) = 0; %delete other half of nacent synapse
                        nField(conTo) = 0; % delete potential synapse
                        
                        pField(clearVox) = 0; %delete other half of nacent synapse
                        pField(conTo) = 0; % delete potential synapse
                        
                        sField(clearVox) = 0;
                        sField(conTo) = 0;
                    end % if there is a potential synapse to deal with
                    
                end % if vox is locked
            end % if there is a synapse
        end % if clearVox is a terminal
    end %loop all retractions
    
    
    %% FORM SYNAPSE
    for c = 1:cellNum  %scale nacent values to reflet fraction for cell
        cellNacent = find( (nField>0) & (iField == c));
        nField(cellNacent) = 1/length(cellNacent);
    end
    
    favList = [];
    for c = 1:cellNum  %scale nacent values to reflet fraction for cell
        cellNacent = find( (nField>0) & (iField == c)); %find all nacent
        
        conTo = pField(cellNacent); %find nacent partners
        frac = nField(conTo); %find nacent partner values
        fav = find(frac == max(frac),1);
        favList = cat(1,favList,cellNacent(fav),conTo(fav));
        
    end
    
    %%Find doubles
    sortFav = sort(favList);
    makeSyn = sortFav(sortFav(1:end-1)-sortFav(2:end)==0);
    
     sField(makeSyn) = sField(makeSyn)+.01; %add to synapses
     nField(sField>=1) = 0; % once synapses is functional (>=1), eliminate nacent. 
    
    %% paint result
    colorList = cat(1,[0 0 0],cell.color)*256; % get colors
    R(:) = colorList(iField+1,1);
    G(:) = colorList(iField+1,2);
    B(:) = colorList(iField+1,3);
    C = cat(3,sum(R,3),sum(G,3),sum(B,3))*.5;
    
%     gFsum = repmat(sum(gField,3),[1 1 3]).* repmat(rand(fsize(1),fsize(2)),[1 1 3]);
%     C(gFsum>0) = C(gFsum>0) + gFsum(gFsum>0)*200;
    
    
    C2 = C*0;
    C2(:,:,3) = (sum(pField>0,3)-sum(sField>0,3))*100;
    C2(:,:,2) = sum(sField>0,3)*100;
    C2(:,:,1) = sum(nField,3)*300 + (double(sum(nField,3)>0) * 70)-sum(sField>0,3)*100; %show nacent synapses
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



