function uiTrait

if exist('RG')
set(RG,'Visible','off') %make Gui visible
end
RG = figure('Visible','off','Position',[10,10,600,450]);
%Display = axes('Units','pixels','Position',[10,10,500,500]);
% %% Display Gui
% set(RG,'Name','Set Traits')
% %movegui(RG,'center')
% set(RG,'Visible','on') %make Gui visible
% 

x1 = 20; y1 = 300; x2 = 60; y2 = -20; xbs = 15; ybs = 15;
att1 = 10; xnum = 1; ynum = 1;

shiftRight = [x2 0 0 0; x2 0 0 0; x2 0 0 0; x2 0 0 0];
shiftDown = [0 y2 0 0; 0 y2 0 0; 0 y2 0 0; 0 y2 0 0];
shiftPart = [-100 0 50 0];

traitPts = 100;
traits = zeros(13,8);  % 

bodyParts = {'head       ';'thorax     ';'neck       ';'front leg  ';'mid leg    ';...
'hind leg   ';'abdomen    ';'front wings';'hind wings ';'antenna    ';...
'maxilla    ';'mandibles  ';'pedipalps  '};

attString ={'strength'; 'length'; 'armor'; 'venom';  'col1' ;'col2'; 'pat';  'spine'};

startPos = [x1 , y1 - y2 * ynum-1, xbs,ybs;
    x1 + xbs * 3 - 2, y1 - y2 * ynum, xbs,ybs;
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


mapAtt = [];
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

%% Initialize the GUI.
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
    
    xnum = 1; butPos = startPos + shiftRight + xnum + shiftDown * ynum;
    
    function up1_Callback(source,eventdata)
        pressPos = get(source,'Position'); 
        pressPos = pressPos(1:2);
        bNum = round((pressPos - startPos(2,1:2))./[x2 y2]);
        [traits traitPts] = calcTraits(traits,bNum,1,traitPts);
        xCol = find(mapAtt(:,2)==bNum(2)); yCol = find(mapAtt(:,3)==bNum(1));
        handIt = mapAtt(intersect(xCol,yCol),1);
        set(handIt,'String',num2str(traits(bNum(2),bNum(1)))); 
    end
    function dn1_Callback(source,eventdata)
        pressPos = get(source,'Position'); 
        pressPos = pressPos(1:2);
        bNum = round((pressPos - startPos(1,1:2))./[x2 y2]);
        [traits traitPts] = calcTraits(traits,bNum,-1,traitPts);
        xCol = find(mapAtt(:,2)==bNum(2)); yCol = find(mapAtt(:,3)==bNum(1));
        handIt = mapAtt(intersect(xCol,yCol),1);
        set(handIt,'String',num2str(traits(bNum(2),bNum(1))));  
    end

end