function uiTrait
global traits atts

if exist('RG')
set(RG,'Visible','off') %make Gui visible
end
figureSize = [10,10,620,450];
RG = figure('Visible','off','Position',figureSize);
%Display = axes('Units','pixels','Position',[10,10,500,500]);
%% Display Gui
set(RG,'Name','Set Traits')
%movegui(RG,'center')
set(RG,'Visible','on') %make Gui visible

partNum = 14;
propNum = 8;

traits = zeros(partNum,propNum);  % 

atts.traitPts = 100;
atts.strength = zeros(partNum,1);

%%%%%%%%%%%% Load/ Save %%%%%%%%%%%%%%%
startName = 'new';
loadTraits = uicontrol('Style','pushbutton','Position',[1,figureSize(4) - 20, 50, 20], 'String','Load File','Callback',{@load_Callback});
fileName =  uicontrol('Style','edit','Position',[50,figureSize(4) - 20, 150, 20], 'String',startName);
saveTraits = uicontrol('Style','pushbutton','Position',[200,figureSize(4) - 20, 50, 20], 'String','Save File','Callback',{@save_Callback});


%%%% Show Attributes %%%%%%%%%%5
traitPoints = uicontrol('Style','text','Position',[figureSize(3)-50,figureSize(4)-30,50,30],...
    'String',atts.traitPts,'FontSize',16);
sayTP = uicontrol('Style','text','Position',[figureSize(3)-100,figureSize(4)-30,50,30],...
    'String','Trait Points');


%%%%%%%%%%%%%%% CREATE TRAIT MATRIX %%%%%%%%%%%%%%%%%%%%%%%
x1 = 20; y1 = 300; x2 = 60; y2 = -20; xbs = 15; ybs = 15;
att1 = 10; xnum = 1; ynum = 1;

shiftRight = [x2 0 0 0; x2 0 0 0; x2 0 0 0; x2 0 0 0];
shiftDown = [0 y2 0 0; 0 y2 0 0; 0 y2 0 0; 0 y2 0 0];
shiftPart = [-100 0 50 0];

bodyParts = {'head       ';'thorax     ';'neck       ';'front leg  ';'mid leg    ';...
'hind leg   ';'abdomen    ';'front wings';'hind wings ';'antenna    ';...
'maxilla    ';'mandibles  ';'pedipalps  '; 'stinger'};

attString ={'mass'; 'length'; 'armor'; 'venom';  'col1' ;'col2'; 'pat';  'spine'; 'strength'};

startPos = [x1 , y1 - y2 * ynum-1, xbs,ybs;     %down button
    x1 + xbs * 3 - 2, y1 - y2 * ynum, xbs,ybs;  % up buttong
    x1  + xbs , y1 - y2 * ynum, xbs * 2 - 2,ybs;
    x1  , y1 - y2 * ynum-1, xbs*4-3,ybs];

%%%%%%%%%%%%%%%%%%%%%%%header%%%%%%%%%%%%%%%%%%%
butPos = startPos + shiftRight * xnum;
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});

xnum = xnum + 1; butPos = startPos + shiftRight * (xnum);
att1u = uicontrol('Style','text','Position',butPos(4,:), 'String',attString{xnum});


mapAtt = []; mapStrength = [];
xnum = 1;
%%%%%%%%%%%%%%%%%%%%%%%% row 1%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{1});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];


xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];


xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum]; 

%%%%%%%%%%%%%%%%%%%%%%%% row 2%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{2});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];


%%%%%%%%%%%%%%%%%%%%%%%% row 3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{3});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];


%%%%%%%%%%%%%%%%%%%%%%%% row 4 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{4});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 5 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{5});


up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 6 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{6});


up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];


%%%%%%%%%%%%%%%%%%%%%%%% row 7 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{7});


up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];


%%%%%%%%%%%%%%%%%%%%%%%% row 8 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{8});


up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];


%%%%%%%%%%%%%%%%%%%%%%%% row 9 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{9});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 10 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;

bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{10});


up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 11 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;
bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{11});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 12 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;
bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{12});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 13 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;
bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{13});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];

%%%%%%%%%%%%%%%%%%%%%%%% row 14 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ynum = ynum + 1; 
xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;
bodyPart = uicontrol('Style','text','Position',butPos(3,:) + shiftPart, 'String',bodyParts{13});

up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:), 'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:), 'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:), 'String',traits(ynum,xnum)); mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum]; mapAtt(size(mapAtt,1)+1,1:3) = [att1u ynum xnum];

xnum = xnum + 1; butPos = startPos + shiftRight * xnum + shiftDown * ynum;
strengthText = uicontrol('Style','text','Position',butPos(3,:), 'String',atts.strength(ynum)); 
mapStrength(size(mapStrength,1)+1,1:3) = [strengthText ynum xnum];


%%%%%%%%%%%%%%%%%%%%%%%%%%%% Initialize the GUI.  %%%%%%%%%%%%%%%%%%5555
% Change units to normalized so componets resize automatcally.
%set([GetFolder,ShowFile,Display,ON,OFF,BI,Other,Notes,...
%    Save,AgeStr,TypeStr,Age,Type],'Units','normalized');

[x1 + x2 * xnum, y1 - y2 * ynum-1, xbs,ybs];
%% Display Gui
set(RG,'Name','Set Traits')
%movegui(RG,'center')
set(RG,'Visible','on') %make Gui visible

%% Callbacks
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
    function load_Callback(source,eventdata)
		[TFN TPN] = GetMyFile;
        TFNs = TFN(1:find(TFN=='.',1)-1);
        set(fileName,'String',TFNs);
        gotTraits = load([TPN TFN]);
        atts = gotTraits.atts
        traits = gotTraits.traits
        recalc
        
    end
    function save_Callback(source,eventdata)
        TPN = GetMyDir;
        TFNs = get(fileName,'String');
        TFN = [TFNs '.mat'];
        save([TPN TFN],'traits','atts')
        set(traitPoints,'String',atts.traitPts);

    end
    
    function up1_Callback(source,eventdata)
        pressPos = get(source,'Position'); 
        pressPos = pressPos(1:2);
        bNum = round((pressPos - startPos(2,1:2))./[x2 y2]);
        [traits atts] = calcTraits(traits,bNum,1,atts);
        
        %% draw
        xCol = find(mapAtt(:,2)==bNum(2)); yCol = find(mapAtt(:,3)==bNum(1));
        handIt = mapAtt(intersect(xCol,yCol),1);
        set(handIt,'String',num2str(traits(bNum(2),bNum(1)))); 
        handIt = mapStrength(bNum(2),1);
        set(handIt,'String',atts.strength(bNum(2)));
        set(traitPoints,'String',atts.traitPts);

    end
    function dn1_Callback(source,eventdata)
        pressPos = get(source,'Position'); 
        pressPos = pressPos(1:2);
        bNum = round((pressPos - startPos(1,1:2))./[x2 y2]);
        [traits  atts] = calcTraits(traits,bNum,-1,atts);
        
		%% draw
		xCol = find(mapAtt(:,2)==bNum(2)); yCol = find(mapAtt(:,3)==bNum(1));
        handIt = mapAtt(intersect(xCol,yCol),1);
        set(handIt,'String',num2str(traits(bNum(2),bNum(1)))); 
        handIt = mapStrength(bNum(2),1);
        set(handIt,'String',atts.strength(bNum(2)));
        set(traitPoints,'String',atts.traitPts);
        recalc
    end
    
    
    function recalc
        %% write Traits       
        for y = 1: size(traits,1);    for x = 1: size(traits,2);
                butPos = startPos + shiftRight * xnum + shiftDown * ynum;
                xCol = find(mapAtt(:,2)==y); yCol = find(mapAtt(:,3)==x);
                handIt = mapAtt(intersect(xCol,yCol),1);
                set(handIt,'String',num2str(traits(y,x)));
        end, end
        %% write strength
         for y = 1: size(traits,1); 
            [traits  atts] = calcTraits(traits,[1 y],0,atts);
            handIt = mapStrength(y,1);
            atts.strength(y)
            set(handIt,'String',atts.strength(y));
         end
         set(traitPoints,'String',atts.traitPts);
        
    end

end

















