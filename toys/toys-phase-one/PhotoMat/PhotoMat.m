function PhotoMat

F = figure('Visible','off','Position',[10,10,1261,788]);
Display = axes('Units','pixels','Position',[100,10,1152,768]);


GetFile = uicontrol('Style','pushbutton',...
    'String','Get File',...
    'Callback',{@GetFile_Callback},...
    'Position',[10,570,80,20]);
ShowFile= uicontrol('Style','text','Position',[10,530,80,40],...
    'String','No File Selected');
DisplayOrig = uicontrol('Style','pushbutton',...
    'String','Display Original','Callback',{@DisplayOrig_Callback},...
    'Position',[10,510,80,20]);
SumToBW = uicontrol('Style','pushbutton','Position',[10,470,80,20],...
    'String','Sum to BW',...
    'Callback',{@SumToBW_Callback});
MedToBW = uicontrol('Style','pushbutton','Position',[10,440,80,20],...
    'String','Med to BW',...
    'Callback',{@MedToBW_Callback});

%%RGB sliders
ColorBox = uicontrol('Style','frame','Position',[5,5,90,240]);
Balance = uicontrol('Style','text','Position',[10,210,80,30],...
    'String','  Color Balance    R       G       B ');
R = uicontrol('Style','slider','Position',[10,10,24,200],...
    'Min',-3,'Max',3,'SliderStep',[0.01 0.2],'Value',1,...
    'String','R','Callback',{@R_Callback});
G = uicontrol('Style','slider','Position',[38,10,24,200],...
     'Min',-3,'Max',3,'SliderStep',[0.01 0.2],'Value',1,...
    'String','B','Callback',{@G_Callback});
B = uicontrol('Style','slider','Position',[66,10,24,200],...
     'Min',-3,'Max',3,'SliderStep',[0.01 0.2],'Value',1,...
    'String','G','Callback',{@B_Callback});




%% Initialize the GUI.
% Change units to normalized so componets resize automatcally.
set([GetFile,ShowFile,Display,DisplayOrig,SumToBW,MedToBW],'Units','normalized');
set(F,'Name','PhotoMat')
movegui(F,'center')
set(F,'Visible','on') %make Gui visible

%% Initialize Variables
I=0;
r=1;g=1;b=1;
%% Callbacks
    function  GetFile_Callback(source,eventdata)
        clear all
        [DFN DPN]=uigetfile('*.*');
        DPN='C:\Documents and Settings\a\My Documents\My Pictures\2006_12_30\'
        DFN='IMG_2435.JPG'
        ShowFile= uicontrol('Style','text','Position',[10,530,80,40],...
        'String',DFN) ; 
        I=double(imread([DPN DFN]));
        I=I(600:800,600:800);
        Ic=I;
        image(uint8(Ic))
    end

    function DisplayOrig_Callback(source,eventdata)
        Ic=I;
        image(Ic)
    end

    function SumToBW_Callback(source,eventdata)
        colormap gray(255)
        if ~exist('IbwS','var')
            IbwS=sum(double(I),3);
        end
        Ic=IbwS;
        image(Ic*255/max(Ic(:)))
    end

    function MedToBW_Callback(source,eventdata)
        colormap gray(255)
        if ~exist('IbwM','var')
                Ic=uint16(I);
                Imax=max(Ic,[],3);
                Imin=min(Ic,[],3);
                IbwM=uint16(sum(Ic,3))-Imax-Imin;
        end
        Ic=IbwM;
        image(Ic*255/max(Ic(:)))
    end

    function R_Callback(source,eventdata)
       r=get(R,'Value') 
       
       Ic=I(:,:,1) * r + I(:,:,2) * g + I(:,:,3) *b;
       image(Ic*255/max(Ic(:)))
    end
    
    function G_Callback(source,eventdata)
       g=get(G,'Value')
       Ic=I(:,:,1) * r + I(:,:,2) * g + I(:,:,3) *b;
       image(Ic*255/max(Ic(:)))
    end

    function B_Callback(source,eventdata)
        b=get(B,'Value')
       Ic=I(:,:,1)*r + I(:,:,2) * g + I(:,:,3) *b;
       image(Ic*255/max(Ic(:)))
    end


end