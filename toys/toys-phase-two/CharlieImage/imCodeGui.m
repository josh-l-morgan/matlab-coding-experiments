function[proceed] = imCodeGui()
%Display and edit results

%% Make Figure
RG = figure('Visible','off','Position',[100,100,500,600]);

%% Buttons

% ReadyStr = uicontrol('Style','text','Position',[10,50,280,50],...
%     'String','Proced to Retake?','FontSize',20);
ReadyYes = uicontrol('Style','pushbutton','Position',[10,10,130,30],...
    'String','Yes','Callback',{@ReadyYes_Callback},'FontSize',20);
ReadyNo = uicontrol('Style','pushbutton','Position',[160,10,130,30],...
    'String','No','Callback',{@ReadyNo_Callback},'FontSize',20);


%% Initialize the GUI.

colormap gray(256);
fsize = 7;
field = zeros(fsize);
fieldAx = axes('Units','pixels','Position',[1,100,500,500]);

set(RG,'Menubar','none')
set(RG,'Visible','on') %make Gui visible

iAx = image(~field*255)
get(iAx, 'CData')

for i = 1:10
    
    [pressed Ax] = drawIn;
    if ~isstruct(pressed)
    pressed = round(pressed);
    pressed((pressed<1)|(pressed>fsize))=0;
    pressed= pressed(prod(pressed,2)>0,:);
    if ~isempty(pressed)
       field = 255 - get(iAx,'CData') 
       pind = sub2ind(size(field),pressed(:,2),pressed(:,1));
       field(pind) = 255;
    end
    iAx = image(255-field),pause(.01)
    end
end
waitfor(RG, 'Visible','off') 
proceed = get(gcf, 'userdata');
close(RG)
%% Cell data Management

    %%Set Ready State
    function[answer] = ReadyYes_Callback(source,eventdata)
        set(gcf, 'userdata', 1); 
        set(RG, 'Visible','off') 
        
    end
    function[answer] =  ReadyNo_Callback(source,eventdata)
        set(gcf, 'userdata',0); 
        set(RG, 'Visible','off') 
    end

end