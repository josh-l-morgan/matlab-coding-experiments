function Scorched
'start'
% Play Scorched earth

%% Set up Controls
F = figure('Visible','off','Position',[10,10,1200,600]);

Reset = uicontrol('Style','pushbutton',...
    'String','Reset','Position',[10,70,50,20],...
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
Challenge=5;
Harder = uicontrol('Style','pushbutton',...
    'String','Harder','Position',[130,50,50,20],...
    'Callback',{@Harder_Callback});
Easier = uicontrol('Style','pushbutton',...
    'String','Easier','Position',[130,10,50,20],...
    'Callback',{@Easier_Callback});
Difficulty = uicontrol('Style','text','String',Challenge,...
        'Position',[130,30,50,20]);  

Ammo = uicontrol('Style','popupmenu',...
    'String',{...
    'Shell      Dam=20    Rad=20    Cost=0',...
    'Spread     Dam=10    Rad=100   Cost=10',...
    'Scud       Dam=100   Rad=10    Cost=10',...
    'Nuke       Dam=50    Rad=50    Cost=25'},...
    'Position',[250,10,70,30],...
    'Callback',{@Ammo_Callback});
Cash  = uicontrol('Style','text','String','Cash= ',...
    'Position',[250,40,70,30]);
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


%%Move
MoveLeft = uicontrol('Style','pushbutton','String','Move Left',...
    'Position',[360,50,60,20],...
    'Callback',{@MoveLeft_Callback});
MoveRight = uicontrol('Style','pushbutton','String','Move Right',...
    'Position',[572,50,60,20],...
    'Callback',{@MoveRight_Callback});
ShowFuel = uicontrol('Style','text','String','Fuel',...
    'Position',[420,50,152,20]);





Fire = uicontrol('Style','pushbutton',...
    'String','Fire','Position',[1050,20,100,40],...
    'Callback',{@Fire_Callback});
Turn=1;
WhosTurn = uicontrol('Style','text',...
    'String','Your Turn',...
    'Position',[190,50,50,20]);
ShowTurn = uicontrol('Style','text',...
    'String',Turn,'FontSize',20',...
    'Position',[190,10,50,40]);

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
TankPower=zeros(TankNum,1)+200;
[Tank,TankPos,TankHealth,TankAngle]=MakeTanks(field,TankNum);
TankNum=2; TankNum2=TankNum;
Players2=Players;
image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
ShowHealth(TankHealth)
TankCash=ones(TankNum,1)*100;
Cost=[0 10 10 25];
Fuel=20;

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
    function Harder_Callback(source,eventdata)
        Challenge=Challenge+1;
        Challenge=min(Challenge,10);
        Difficulty = uicontrol('Style','text','String',Challenge,...
            'Position',[130,30,50,20]);   
    end
    function Easier_Callback(source,eventdata)
        Challenge=Challenge-1;
        Challenge=max(Challenge,1);
        Difficulty = uicontrol('Style','text','String',Challenge,...
        'Position',[130,30,50,20]);    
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
        [Tank,TankPos,TankHealth,TankAngle]=MakeTanks(field,TankNum);
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
        TankPower=zeros(TankNum,1)+200; Agra=0; Previous=0;
        TankHealth=zeros(1,TankNum)+100;
        ShowHealth(TankHealth)
        Turn=1;
        TankCash=ones(TankNum,1)*100;
        if Players==0
            [AIangle,AIpower,AIammo]=AI(Turn,TankPos,TankHealth,TankCash,Agra,Previous,field,TankAngle,Challenge);
                set(Power,'Value',AIpower);TankPower(Turn)=AIpower;
                set(Angle,'Value',AIangle);TankAngle(Turn)=AIangle;
                set(Ammo,'Value',AIammo);
                pause(.3)
                set(Fire,'Enable','on')
                Fire_Callback
        end %if no players
        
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

    function MoveLeft_Callback(source,eventdata)
        if Fuel>0
        Fuel = Fuel -1;
        TankPos(Turn,2)=max(TankPos(Turn,2)-3,1);
        TankPos(Turn,1)=max(find(field(:,TankPos(Turn,2))));
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
        end
        ShowFuel = uicontrol('Style','text','String',Fuel,...
         'Position',[420,50,152,20]);


    end

    function MoveRight_Callback(source,eventdata)
        if Fuel>0
        Fuel = Fuel - 1;
        TankPos(Turn,2)=min(TankPos(Turn,2)+3,size(field,2));
        TankPos(Turn,1)=max(find(field(:,TankPos(Turn,2))));
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
        end
        ShowFuel = uicontrol('Style','text','String',Fuel,...
         'Position',[420,50,152,20]);


    end

    function Fire_Callback(source,eventdata)
        if TankCash(Turn)-Cost(get(Ammo,'Value'))>=0
            set(Fire,'Enable','off');
            TankCash(Turn)=TankCash(Turn)-Cost(get(Ammo,'Value')); %Spend money
            TankCash=max(0,TankCash);
            Cash  = uicontrol('Style','text','String',['Cash=' num2str(TankCash(Turn))],...
            'Position',[250,40,70,30]);
            [field,TankHealth,Bonus]=Shoot(field,Turn,TankPos,Tank,TankHealth,TankAngle,TankPower,get(Ammo,'Value'));
            TankCash(Turn)=TankCash(Turn)+Bonus;
            [field,TankPos]=Gravity(field,TankPos,TankAngle,TankHealth,Turn);
            ShowHealth(TankHealth)
            NextTurn %change Turns
            set(Fire,'Enable','on');
        else
            NoCash = uicontrol('Style','text',...
            'String','Not Enough Cash','Position',[1050,20,100,40]);
            pause(1)
            set(NoCash,'Visible','off')
        end
        
    end
            
    function NextTurn
        LiveTanks=find(TankHealth>0);
        Fuel=20;
        if size(LiveTanks,2)>1
            if find(LiveTanks==Turn)+1>size(LiveTanks,2)
                Turn=LiveTanks(1);
            else
                Turn=find(LiveTanks==Turn)+1;
            end
           
            ShowTurn = uicontrol('Style','text',...
            'String',Turn,'FontSize',20',...
            'Position',[190,10,50,40]);
            set(Angle,'Value',TankAngle(Turn))
            AngleText = uicontrol('Style','text','String',round(TankAngle(Turn)),...
            'Position',[602,30,30,20]);
            set(Power,'Value',TankPower(Turn))
            PowerLevel = uicontrol('Style','text','String',round(TankPower(Turn)),...
            'Position',[602,10,30,20]);
            Cash  = uicontrol('Style','text','String',['Cash=' num2str(TankCash(Turn))],...
            'Position',[250,40,70,30]);
            if Turn>Players %if tank not a player
                pause(.3)
                Agra=1;Previous=1;
                [AIangle,AIpower,AIammo]=AI(Turn,TankPos,TankHealth,TankCash,Agra,Previous,field,TankAngle,Challenge);
                set(Power,'Value',AIpower);TankPower(Turn)=AIpower;
                set(Angle,'Value',AIangle);TankAngle(Turn)=AIangle;
                set(Ammo,'Value',AIammo);
                pause(.3)
                set(Fire,'Enable','on')
                Fire_Callback
            end
        else
            Winner=uicontrol('Style','text',...
                'String',['Player ' num2str(find(TankHealth>0)) ' Wins'],...
                'Position',[300,200,600,100],...
                'FontSize',50);
                pause(5)
                Reset_Callback
        end
        image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn)))
        set(Ammo,'Value',1) 
    end
%%ADD later =>>>> ButtonDownFcn






end


