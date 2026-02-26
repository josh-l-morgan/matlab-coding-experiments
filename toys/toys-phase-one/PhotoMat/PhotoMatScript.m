
        clear all
        [DFN DPN]=uigetfile('*.*');
        ShowFile= uicontrol('Style','text','Position',[10,530,80,40],...
        'String',DFN) ; 
        I=imread([DPN DFN]);

 
        colormap gray(255)
        if ~exist('IbwM','var')
                I=uint16(I);
                Imax=max(I,[],3);
                Imin=min(I,[],3);
                Imed=uint16(sum(I,3))-Imax-Imin;
        end
        Ic=IbwM;
        image(Ic*255/max(Ic(:)))
