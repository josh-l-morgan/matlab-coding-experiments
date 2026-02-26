function uiTrait
global attackHandle showAttackLimbs traits bP typeHandles

figureSize = [10,10,680,510];
RG = figure('Visible','on','Position',figureSize);

partNum = 14;
propNum = 8;

traits = zeros(partNum,propNum);  % 
traits(9,1) = 1;
atts.traitPts = 100;
atts.strength = zeros(partNum,1);
atts.brain = 1;

%%%%%%%%%%%% Load/ Save %%%%%%%%%%%%%%%
startName = 'new';
loadTraits = uicontrol('Style','pushbutton','Position',[1,figureSize(4) - 20, 50, 20], 'String','Load File','Callback',{@load_Callback});
fileName =  uicontrol('Style','edit','Position',[50,figureSize(4) - 20, 150, 20], 'String',startName);
saveTraits = uicontrol('Style','pushbutton','Position',[200,figureSize(4) - 20, 50, 20], 'String','Save File','Callback',{@save_Callback});

%% Explanation
explanation = ['Strength determines stability, crushing and grapling ability.  Secondary',...
    'functions of a given bodypart are also determined by strength. Length determines ',...
    'range and speed.  Striking force is determined by speed and mass. Spines ',...
    'add piercing damage to any blow.  Surface area (determined by mass and length) ',...
    'determines the probability that a part is hit by an attack.'];
showExplanation = uicontrol('Style','text','Position',...
   [figureSize(3) - 200, figureSize(4) - 200, 200,150],'HorizontalAlignment','left',...
   'String',explanation); 

%%%% Show Attributes %%%%%%%%%%5
traitPoints = uicontrol('Style','text','Position',[figureSize(3)-50,figureSize(4)-30,50,30],...
    'String',atts.traitPts,'FontSize',16);
sayTP = uicontrol('Style','text','Position',[figureSize(3)-100,figureSize(4)-30,50,30],...
    'String',{'Available'; 'Mass'});





%% Body Plan

attStart = [1 figureSize(4)-50 0 0];
classList = {'Custom';'Bipod'; 'Hexapod' ; 'Arachnid'; 'Chilopod'};
% bP = getBodyPlan('Custom');
pickClass = uicontrol('Style','popupmenu','Position',attStart + [ 0 0 100 30],...
    'Min', 0, 'Max', 1,'String',classList,...
    'Callback',{@setClass_Callback}) ;
set(pickClass,'Value',1)
setClass_Callback(pickClass);

aPropNum = length(attackList);
limbNum = 7;
atts.attack = zeros(limbNum,aPropNum);
aIDs = bP.attackLimbs;

%% Speed
atts.speeds = zeros(5,1);
for i = 1: length(atts.speeds);    aS{i} = num2str(atts.speeds(i)); end
speedList = {'SPEED'; ['walk = ' aS{1}]; ['run = ' aS{2}]; ['rush = ' aS{3}];...
    ['flight = ' aS{4}];[ 'hover = ' aS{5}]};
showSpeed = uicontrol('Style','text','Position', [10 figureSize(4) - 130 60 80], 'String',speedList,...
    'HorizontalAlign','left');

%% Stability
atts.stability = zeros(5,1);
for i = 1: length(atts.stability);    aS{i} = num2str(atts.stability(i)); end
stabilityList = {'STABILITY'; ['walk = ' aS{1}]; ['run = ' aS{2}]; ['rush = ' aS{3}];...
    ['flight = ' aS{4}];[ 'hover = ' aS{5}]};
showStability = uicontrol('Style','text','Position', [70 figureSize(4) - 130 70 80], 'String',stabilityList,...
    'HorizontalAlign','left');


%% Defense
atts.defense = zeros(3,1);
for i = 1: length(atts.defense);    dS{i} = num2str(atts.defense(i)); end
defenseList = {'DEFENSE'; ['Armor = ' dS{1}];[ 'Dodge = ' dS{2}]; ['Riposte = ' dS{3}]};
showDefense = uicontrol('Style','text','Position',[10 figureSize(4) - 200 100 60],...
    'String',defenseList,'HorizontalAlign','left');


%%%%%%%%%%%%%%% CREATE TRAIT MATRIX %%%%%%%%%%%%%%%%%%%%%%%
x1 = 80; y1 = 270; x2 = 60; y2 = -20; xbs = 15; ybs = 15;
att1 = 10; xnum = 1; ynum = 1;

shiftRight = [x2 0 0 0; x2 0 0 0; x2 0 0 0; x2 0 0 0];
shiftDown = [0 y2 0 0; 0 y2 0 0; 0 y2 0 0; 0 y2 0 0];
shiftPart = [-80 0 50 0];


attString ={'mass'; 'length'; 'armor'; 'venom';  'col1' ;'col2'; 'pat';  'spine'; 'strength'};

startPos = [x1 , y1 - y2 * ynum-1, xbs,ybs;     %down button
    x1 + xbs * 3 - 2, y1 - y2 * ynum, xbs,ybs;  % up buttong
    x1  + xbs , y1 - y2 * ynum, xbs * 2 - 2,ybs;
    x1  , y1 - y2 * ynum-1, xbs*4-3,ybs];

%%%% Make Trait button matrix
for xnum = 1: propNum +1
    butPos = startPos + shiftRight * xnum;
    att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});
end

numParts = length(bodyParts);
mapAtt = []; mapStrength = [];
for ynum = 1: numParts
    for xnum = 1:propNum +1
        butPos = startPos + shiftRight * xnum + shiftDown * ynum;
        if xnum <= propNum
        if xnum == 1
            bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{ynum},...
                'HorizontalAlignment','left');
        end
        %% make buttons
        up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
        dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
        att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum),...
            'ForegroundColor',[0 0 0] + ~allowPart(ynum)); 
        mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; 

        else % write strength
            strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum));
            mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];
        end
    end
end



%%%%%%%%%%%%%%%%%%%%%%%%%%%% Initialize the GUI.  %%%%%%%%%%%%%%%%%%5555
set(RG,'Name','Set Traits')
recalc
set(RG,'Visible','on') %make Gui visible

%% Callbacks
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
    function load_Callback(source,eventdata)
		[TFN TPN] = GetMyFile;
        TFNs = TFN(1:find(TFN=='.',1)-1);
        set(fileName,'String',TFNs);
        gotTraits = load([TPN TFN]);
        atts = gotTraits.atts;
        traits = gotTraits.traits;
        recalc
    end

    function save_Callback(source,eventdata)
        TPN = GetMyDir;
        TFNs = get(fileName,'String');
        TFN = [TFNs '.mat'];
        save([TPN TFN],'traits','atts')
        set(traitPoints,'String',atts.traitPts);

    end
    
    function setClass_Callback(source,eventdata)

        bClass = get(source,'Value');
        bP = getBodyPlan(classList{bClass});
        bodyParts = bP.bodyParts; numPart = length(bodyParts);
        allowPart = zeros(numPart,1);
        allowPart(bP.Allow) = 1;
        
        %% Type
        startType = [5 270 65 18];
        shiftType = [0 -20 0 0];
        for y = 1: length(bodyParts)
            pickType = uicontrol('Style','popupmenu','Position',startType + shiftType * (y -1) ,...
                'Min', 0, 'Max', 1,'String',bP.typeList{y},...
                'Callback',{@setType_Callback}) ;
            typeHandles(y) = pickType;
        end
        
        %% Attack
        attackList ={ 'range', 'speed', 'capture', 'crush', 'strike', 'pierce', 'poison'};
        aPropNum = length(attackList);
        limbNum = 7;
        atts.attack = zeros(limbNum,aPropNum);
        aIDs = bP.attackLimbs;
        aStart = [170 figureSize(4) - 60 25 10];
        aSR = [25 0 0 0]; aSD = [0 -15 0 0];
        showAttacks = uicontrol('Style','text','Position',aStart + [-25 0 25 0],'String','ATTACK');
        for y = 1 : aPropNum;
            aPos = aStart + aSD *y;
            showAttack = uicontrol('Style','text','Position',aPos+ [-25 0 30 0],'String',attackList{y},...
                'HorizontalAlign','left');
        end
        clear showAttackLimbs attackHandle
        for x = 1 : limbNum
            
            length(aIDs)
            aPos = aStart + aSR *x;
            if x <= length(aIDs) %if a valid limb
                bPstring = bodyParts(aIDs(x));
                attackString = num2str(atts.attack(y,x),2);
            else %or leave blank
                bPstring = ''; attackString = '';
            end
            showAttackLimbs(x) = uicontrol('Style','text','Position',aPos ,'String',bPstring);
            for y = 1: aPropNum;
                aPos = aStart + aSD * y + aSR * x;
                showAttack = uicontrol('Style','text','Position',aPos,'String',attackString);
                attackHandle(y,x) = showAttack;
            end
        end
        
        

    end
    
    function up1_Callback(source,eventdata)
        pressPos = get(source,'Position'); 
        pressPos = pressPos(1:2);
        bNum = round((pressPos - startPos(2,1:2))./[x2 y2]);
        [traits atts] = calcTraits(traits,atts,bP,bNum,1);
        recalc

    end

    function dn1_Callback(source,eventdata)
        pressPos = get(source,'Position'); 
        pressPos = pressPos(1:2);
        bNum = round((pressPos - startPos(1,1:2))./[x2 y2]);
        [traits  atts] = calcTraits(traits,atts,bP,bNum,-1);
        recalc
    end
    
    function recalc
         
        [traits  atts] = calcTraits(traits,atts,bP);
        
        %% Traits
        for y = 1: size(traits,1);    for x = 1: size(traits,2);
                butPos = startPos + shiftRight * xnum + shiftDown * ynum;
                xCol = find(mapAtt(:,2)==y); yCol = find(mapAtt(:,3)==x);
                handIt = mapAtt(intersect(xCol,yCol),1);
                set(handIt,'String',num2str(traits(y,x)));
        end, end
        
    
        %% Strength 
        for y = 1: size(traits,1); 
            handIt = mapStrength(y,1);
            set(handIt,'String',atts.strength(y));
         end
         set(traitPoints,'String',atts.traitPts);

         %% Speed 
         for i = 1: length(atts.speeds);    aS{i} = num2str(round(atts.speeds(i))); end
         speedList = {'SPEED'; ['walk = ' aS{1}]; ['run = ' aS{2}]; ['rush = ' aS{3}];...
             ['flight = ' aS{4}];[ 'hover = ' aS{5}]};
         set(showSpeed,'String',speedList)

         %% Stability
         for i = 1: length(atts.stability);    aS{i} = num2str(atts.stability(i),2); end
         stabilityList = {'STABILITY'; ['walk = ' aS{1}]; ['run = ' aS{2}]; ['rush = ' aS{3}];...
             ['flight = ' aS{4}];[ 'hover = ' aS{5}]};
         set(showStability,'String',stabilityList)

         %% Defense
         for i = 1: length(atts.defense);    dS{i} = num2str(atts.defense(i),2); end
         defenseList = {'DEFENSE'; ['Armor = ' dS{1}];[ 'Dodge = ' dS{2}];['Riposte = ' dS{3}]};
         set(showDefense,'String',defenseList);
         
         %% Attack
         for x = 1 : length(aIDs)
             for y = 1: aPropNum;
                 set(attackHandle(y,x),'String',num2str(atts.attack(x,y),2))
             end
         end

    end
    
    function setType_Callback(source,eventdata)
        bodyPartID = find(typeHandles == source); 
        typeNum = get(source,'Value');
        bP.type(bodyPartID) = typeNum;
        recalc
    end


end


