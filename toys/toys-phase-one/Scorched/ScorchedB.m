function Scorched

% Play Scorched earth

%% Set up Controls
F = figure('Visible','off','Position',[10,10,1200,600]);

Reset = uicontrol('Style','pushbutton',...
    'String','Reset','Position',[10,80,50,20],...
    'Callback',{@Reset_Callback});

TankNum=2; %Set the number of tanks
FewerTank = uicontrol('Style','pushbutton',...
    'String','- Tanks','Position',[10,10,50,20],...
    'Callback',{@FewerTank_Callback});
MoreTank = uicontrol('Style','pushbutton',...
    'String','+ Tanks','Position',[10,50,50,20],...
    'Callback',{@MoreTank_Callback});
TankNumber = uicontrol('Style','text','String',TankNum,...
        'Position',[10,30,50,20]); 
Players=1; %Set the number of tanks
FewerPlayers = uicontrol('Style','pushbutton',...
    'String','- Players','Position',[70,10,50,20],...
    'Callback',{@FewerPlayers_Callback});
MorePlayers = uicontrol('Style','pushbutton',...
    'String','+ Players','Position',[70,50,50,20],...
    'Callback',{@MorePlayers_Callback});
PlayerNumber = uicontrol('Style','text','String',Players,...
        'Position',[70,30,50,20]);     
    

Ammo = uicontrol('Style','popupmenu',...
    'String',{...
    'Shell      Dam=20    Rad=20    Cost=0',...
    'Spread     Dam=10    Rad=100   Cost=10',...
    'Scud       Dam=100   Rad=10    Cost=10',...
    'Nuke       Dam=50    Rad=50    Cost=25'},...
    'Position',[200,10,70,30],...
    'Callback',{@Ammo_Callback});
Cash  = uicontrol('Style','text','String','Cash= ',...
    'Position',[200,40,70,30]);
Power = uicontrol('Style','slider','String','Power',...
    'Position',[400,10,200,20],...
    'Callback',{@Power_Callback},...
    'Max',1000,'Min',0,...
    'SliderStep',[.001 .1]);  
PowerLevel = uicontrol('Style','text',...
    'Position',[602,10,30,20]);
PowerText = uicontrol('Style','text','String','Power',...
    'Position',[360,10,40,20]);
Angle = uicontrol('Style','slider',...
    'Position',[400,30,200,20],...
    'Callback',{@Angle_Callback},...
    'Max',100,'Min',-100,...
    'SliderStep',[.005 .1]);  
AngleIs = uicontrol('Style','text','String',0,...
    'Position',[602,30,30,20]);
AngleText = uicontrol('Style','text','String','Angle',...
    'Position',[360,30,40,20]);

Fire = uicontrol('Style','pushbutton',...
    'String','Fire','Position',[1050,20,100,40],...
    'Callback',{@Fire_Callback});
Turn=1;
WhosTurn = uicontrol('Style','text',...
    'String','Your Turn',...
    'Position',[140,60,50,20]);
ShowTurn = uicontrol('Style','text',...
    'String',Turn,'FontSize',20',...
    'Position',[140,10,50,50]);

View = axes('Units','pixels','Position',[10,100,1180,500],...
        'XTick',0);
Winner=uicontrol('Style','text',...
                'Position',[300,200,600,100],...
                'FontSize',50,...
                'Visible','off');


%% Initialize the GUI.
% Change units to normalized so componets resize automatcally.
set([F,Reset,Fire,MoreTank, FewerTank,Ammo,TankNumber,View],'Units','normalized');
set(F,'Name','My Scorched Earth')
movegui(F,'center')
set(F,'Visible','on') %make Gui visible


%Initialize Landscape and Tanks
[field]=MakeLand;
[Tank,TankPos,TankHealth]=MakeTanks(field,TankNum);
TankNum=2; TankNum2=TankNum;
Players2=Players;
TankAngle=zeros(TankNum,1);
TankPower=zeros(TankNum,1);
image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
ShowHealth(TankHealth)
TankCash=ones(TankNum,1)*100;
Cost=[0 10 10 25];

%% Callbacks
        
    function MoreTank_Callback(source,eventdata)
        TankNum2=TankNum2+1; 
        TankNum2=max(TankNum2,1);
        TankNumber = uicontrol('Style','text','String',TankNum2,...
            'Position',[10,30,50,20]);   
    end
    function FewerTank_Callback(source,eventdata)
        TankNum2=TankNum2-1; 
        TankNum2=max(1,TankNum2);
        TankNumber = uicontrol('Style','text','String',TankNum2,...
        'Position',[10,30,50,20]);    
    end
    function MorePlayers_Callback(source,eventdata)
        Players2=min(Players2+1,TankNum2);
        Players2=max(Players2,0);
        PlayerNumber = uicontrol('Style','text','String',Players2,...
            'Position',[70,30,50,20]);   
    end
    function FewerPlayers_Callback(source,eventdata)
        Players2=min(Players2-1,TankNum2); 
        Players2=max(0,Players2);
        PlayerNumber = uicontrol('Style','text','String',Players2,...
        'Position',[70,30,50,20]);    
    end


    %%Ammo Selector
    function Ammo_Callback(source,eventdata) 
              % Determine the selected data set.
      str = get(source, 'String');
      val = get(source,'Value');
      % Set current data to the selected data set. (nice structure)
      switch str{val};
      case 'Shell' % User selects Peaks.
         'Shell'
      case 'ClusterBomb' % User selects Membrane.
        'Cluster'
      case 'Scud' % User selects Sinc.
        'Scud'
      case 'Nuke'
          'Nuke'
      end
    end

    %%Reset Button
    function Reset_Callback(source,eventdata)
        set(Winner,'Visible','off')
        TankNum=TankNum2;
        Players=Players2;
        [field]=MakeLand;
        [Tank,TankPos,TankHealth]=MakeTanks(field,TankNum);
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
        TankAngle=zeros(TankNum,1);
        TankPower=zeros(TankNum,1);
        ShowHealth(TankHealth)
        
    end

    %%Sliders
    function Power_Callback(source,eventdata)
        PL=round(get(source,'Value'));
        TankPower(Turn)=PL;
        PowerLevel = uicontrol('Style','text','String',PL,...
        'Position',[602,10,30,20]);
    end
    function Angle_Callback(source,eventdata)
        A=round(get(source,'Value'));
        TankAngle(Turn)=A;
        AngleText = uicontrol('Style','text','String',A,...
        'Position',[602,30,30,20]);
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
    end

    function Fire_Callback(source,eventdata)
        if TankCash(Turn)-get(Ammo,'Value')>0
            TankCash(Turn)=TankCash(Turn)-Cost(get(Ammo,'Value')); %Spend money
            Cash  = uicontrol('Style','text','String',['Cash=' num2str(TankCash(Turn))],...
            'Position',[200,40,70,30]);
            set(Fire,'Enable','off');
            [field,TankHealth,Bonus]=Shoot(field,Turn,TankPos,Tank,TankHealth,TankAngle,TankPower,get(Ammo,'Value'));
            TankCash(Turn)=TankCash(Turn)+Bonus;
            [field,TankPos]=Gravity(field,TankPos,TankAngle,TankHealth,Turn);
            ShowHealth(TankHealth)
            
        %% turn change
        NextTurn
        LiveTanks=find(TankHealth>0);
        if size(LiveTanks,2)>1
            if find(LiveTanks==Turn)+1>size(LiveTanks,2)
                Turn=LiveTanks(1);
            else
                Turn=find(LiveTanks==Turn)+1;
            end
           
            ShowTurn = uicontrol('Style','text',...
            'String',Turn,'FontSize',20',...
            'Position',[140,10,50,50]);
            set(Angle,'Value',TankAngle(Turn))
            AngleText = uicontrol('Style','text','String',TankAngle(Turn),...
            'Position',[602,30,30,20]);
            set(Power,'Value',TankPower(Turn))
            PowerLevel = uicontrol('Style','text','String',TankPower(Turn),...
            'Position',[602,10,30,20]);
            Cash  = uicontrol('Style','text','String',['Cash=' num2str(TankCash(Turn))],...
            'Position',[200,40,70,30]);
        else
            Winner=uicontrol('Style','text',...
                'String',['Player ' num2str(find(TankHealth>0)) ' Wins'],...
                'Position',[300,200,600,100],...
                'FontSize',50);
        end
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
         
        set(Fire,'Enable','on');
        else
            'Not Enough Cash'
        end
        
    end
            
    function NextTurn
        'Next Turn'
    end
%%ADD later =>>>> ButtonDownFcn



end