function aTraits

RG = figure('Visible','off','Position',[10,10,200,520]);
%Display = axes('Units','pixels','Position',[10,10,500,500]);

x1 = 10; y1 = 10; x2 = 10; y2 = 40; xbs = 10; ybs = 10;
att1 = 10; xnum = 1; ynum = 1;
 
butPos = [x1 + x2 * xnum, y1 + y2 * ynum, xbs,ybs;
    x1 + x2 * xnum + xbs, y1 + y2 * ynum, xbs,ybs;
    x1 + x2 * xnum, y1 + y2 * ynum + ybs, xbs * 2,ybs];
up1 = uicontrol('Style','pushbutton','Position',butPos(2,:),...
    'String','+','Callback',{@up1_Callback});
dn1 = uicontrol('Style','pushbutton','Position',butPos(1,:),...
    'String','-','Callback',{@dn1_Callback});
att1u = uicontrol('Style','text','Position',butPos(3,:),...
    'String','?');


%% Initialize the GUI.
% Change units to normalized so componets resize automatcally.
%set([GetFolder,ShowFile,Display,ON,OFF,BI,Other,Notes,...
%    Save,AgeStr,TypeStr,Age,Type],'Units','normalized');





%% Display Gui
set(RG,'Name','Result Viewer')
movegui(RG,'center')
set(RG,'Visible','on') %make Gui visible

%% Callbacks
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    function up1_Callback(source,eventdata)
        att1 = att1+1;
        set(att1u,'String',num2str(att1)), 
    end
    function dn1_Callback(source,eventdata)
        att1 = att1-1;
        set(att1u,'String',num2str(att1)), 
    end

end