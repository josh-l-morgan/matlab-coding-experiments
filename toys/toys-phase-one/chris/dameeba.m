function varargout = dameeba(varargin)
% DAMEEBA M-file for dameeba.fig
%      DAMEEBA, by itself, creates a new DAMEEBA or raises the existing
%      singleton*.
%
%      H = DAMEEBA returns the handle to a new DAMEEBA or the handle to
%      the existing singleton*.
%
%      DAMEEBA('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in DAMEEBA.M with the given input arguments.
%
%      DAMEEBA('Property','Value',...) creates a new DAMEEBA or raises the
%      existing singleton*.  Starting from the left, property value pairs 
are
%      applied to the GUI before dameeba_OpeningFunction gets called.  An
%      unrecognized property name or invalid value makes property 
application
%      stop.  All inputs are passed to dameeba_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help dameeba

% Last Modified by GUIDE v2.5 09-Jan-2006 16:46:09

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @dameeba_OpeningFcn, ...
                   'gui_OutputFcn',  @dameeba_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before dameeba is made visible.
function dameeba_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to dameeba (see VARARGIN)

% Choose default command line output for dameeba
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes dameeba wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = dameeba_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;



function fsizeEdit_Callback(hObject, eventdata, handles)
% hObject    handle to fsizeEdit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of fsizeEdit as text
%        str2double(get(hObject,'String')) returns contents of fsizeEdit as 
a double


% --- Executes during object creation, after setting all properties.
function fsizeEdit_CreateFcn(hObject, eventdata, handles)
% hObject    handle to fsizeEdit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), 
get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function numNodesEdit_Callback(hObject, eventdata, handles)
% hObject    handle to numNodesEdit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of numNodesEdit as text
%        str2double(get(hObject,'String')) returns contents of numNodesEdit 
as a double


% --- Executes during object creation, after setting all properties.
function numNodesEdit_CreateFcn(hObject, eventdata, handles)
% hObject    handle to numNodesEdit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), 
get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in doStuffButton.
function doStuffButton_Callback(hObject, eventdata, handles)
% hObject    handle to doStuffButton (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global DataObj BlobTimer;

% Make sure the timer is stopped.
stop(BlobTimer);

% Grab the blob parameters.
DataObj.numNodes = str2num(get(handles.numNodesEdit, 'String'));
DataObj.fSize = str2num(get(handles.fsizeEdit, 'String'));

% Store where we need to plot stuff.
DataObj.plotHandle = handles.imageAxes;

% Tell the timer function to do some initialization stuff.
DataObj.init = 1;

% Start the timer.
start(BlobTimer);


% --- Executes during object creation, after setting all properties.
function figure1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called
clear global DataObj;
global BlobTimer DataObj;

delete(timerfind('Tag', 'blobtimer'));

% Create the new one to execute at a fixed rate.
BlobTimer = timer('TimerFcn', @BlobOut, 'Period', 0.01, 'Tag', 
'blobtimer',...
                  'ExecutionMode', 'fixedRate');


% --- Executes during object deletion, before destroying properties.
function figure1_DeleteFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% Stop any data recording before we quit.
stop(timerfind('Tag', 'blobtimer'));
delete(timerfind('Tag', 'blobtimer'));

% Get rid of the timer data structure and the
clear global DataObj BlobTimer;

% --- Does all the dirty work of the animation.
function BlobOut(obj, event)
global DataObj;

if DataObj.init == 1
    colormap colorcube;

    %%Set up variables
    DataObj.field = zeros(DataObj.fSize)+57;
    DataObj.blob1f=DataObj.field*0;
    DataObj.numcon=5; %number of times to repeat convolution
    DataObj.dsize=4; %size of disk for convolution filter.
    DataObj.disk=zeros(DataObj.dsize);

    for x=1:DataObj.dsize
        for y=1:DataObj.dsize
            %if sqrt((x-(dsize+1)/2)^2+(y-(dsize+1)/2)^2)<(dsize+1)/2;
            %disk(y,x)=1;
            
DataObj.disk(y,x)=(DataObj.dsize/2-sqrt((x-(DataObj.dsize+1)/2)^2+(y-(DataObj.dsize+1)/2)^2))/(DataObj.dsize/2);
            DataObj.disk(DataObj.disk < 0)=0;
        end
    end

    axes(DataObj.plotHandle);
    image(DataObj.disk*40);

    %%initiate blob
    DataObj.blob1=rand(DataObj.numNodes,5);
    DataObj.blob1(:,1:2)=DataObj.blob1(:,1:2).*10+DataObj.fSize/2-5;

    %%initiate food
    DataObj.food=round(rand(2,1)*(DataObj.fSize-80)+40); %pick position for 
food

    % Make sure we don't call the initialization stuff again.
    DataObj.init = 0;
end

DataObj.blob1f=DataObj.blob1f*0;
DataObj.blob1(:,3:5) = rand(DataObj.numNodes,3)-.5;
cent1(1:2) = mean(DataObj.blob1(:,1:2));

for n=1:DataObj.numNodes
    %look
    yd=cent1(1)-DataObj.blob1(n,1); %y difference to center
    xd=cent1(2)-DataObj.blob1(n,2); %x difference to center

    distc=sqrt(yd^2+xd^2);

    if distc>rand*100
        DataObj.blob1(n,3)=abs(yd)/(abs(yd)+abs(xd))*(yd/abs(yd)); 
%magnitude times direction in y
        DataObj.blob1(n,4)=abs(xd)/(abs(yd)+abs(xd))*(xd/abs(xd)); 
%magnitude times direction in x
    elseif rand>.80,
        yd=DataObj.food(1)-DataObj.blob1(n,1); %y difference to center
        xd=DataObj.food(2)-DataObj.blob1(n,2); %x difference to center
        distc=sqrt(yd^2+xd^2);
        DataObj.blob1(n,3)=abs(yd)/(abs(yd)+abs(xd))*(yd/abs(yd)); 
%magnitude times direction in y
        DataObj.blob1(n,4)=abs(xd)/(abs(yd)+abs(xd))*(xd/abs(xd)); 
%magnitude times direction in
        if distc<1,DataObj.food=round(rand(2,1)*(DataObj.fSize-80)+40); end 
%pick position for food
    end

    %move node
    DataObj.blob1(n,1)=DataObj.blob1(n,1)+DataObj.blob1(n,3);%*blob1(n,5); 
%scale by sin later
    DataObj.blob1(n,2)=DataObj.blob1(n,2)+DataObj.blob1(n,4);%*blob1(n,5);
    DataObj.blob1f(round(DataObj.blob1(n,1)),round(DataObj.blob1(n,2)))=1; 
%color blob field
end %run nodes

%draw on field
DataObj.field=DataObj.field*0+57;
blob1fd=DataObj.blob1f;
for con=1:DataObj.numcon
    blob1fd=conv2(blob1fd,DataObj.disk,'same');
end

DataObj.field(DataObj.food(1),DataObj.food(2))=100; %draw food
DataObj.field(blob1fd>1)=blob1fd(blob1fd>1)+40;
axes(DataObj.plotHandle);
image(DataObj.field);