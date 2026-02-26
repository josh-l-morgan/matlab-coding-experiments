function varargout = cyoaGUI(varargin)
% CYOAGUI MATLAB code for cyoaGUI.fig
%      CYOAGUI, by itself, creates a new CYOAGUI or raises the existing
%      singleton*.
%
%      H = CYOAGUI returns the handle to a new CYOAGUI or the handle to
%      the existing singleton*.
%
%      CYOAGUI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in CYOAGUI.M with the given input arguments.
%
%      CYOAGUI('Property','Value',...) creates a new CYOAGUI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before cyoaGUI_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to cyoaGUI_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help cyoaGUI

% Last Modified by GUIDE v2.5 06-Nov-2013 21:58:00

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
    'gui_Singleton',  gui_Singleton, ...
    'gui_OpeningFcn', @cyoaGUI_OpeningFcn, ...
    'gui_OutputFcn',  @cyoaGUI_OutputFcn, ...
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


% --- Executes just before cyoaGUI is made visible.
function cyoaGUI_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to cyoaGUI (see VARARGIN)

% Choose default command line output for cyoaGUI
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes cyoaGUI wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = cyoaGUI_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in pushbutton_1.
function pushbutton_1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global story

pageNum = story.pageNum;
if length(story.page(pageNum).choiceTarget)>= 1;
    
    pageNum = story.page(pageNum).choiceTarget(1);
    story.pageNum = pageNum;
    story.path = cat(1,story.path,pageNum);
    set(handles.pageText_text,'String',story.page(pageNum).text);
    set(handles.pageNum_text,'String',num2str(pageNum))
    
    for c = 1:4
        pushField = sprintf('pushbutton_%d',c);
        try
            set(getfield(handles,pushField),'String',story.page(pageNum).choiceText{c});
        catch err
            set(getfield(handles,pushField),'String','');
        end
    end
    
end

% --- Executes on button press in pushbutton_2.
function pushbutton_2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global story
pageNum = story.pageNum;

if length(story.page(pageNum).choiceTarget)>= 2;
    
    pageNum = story.page(pageNum).choiceTarget(2);
    story.pageNum = pageNum;
    story.path = cat(1,story.path,pageNum);
    set(handles.pageText_text,'String',story.page(pageNum).text);
    set(handles.pageNum_text,'String',num2str(pageNum))
    
    for c = 1:4
        pushField = sprintf('pushbutton_%d',c);
        try
            set(getfield(handles,pushField),'String',story.page(pageNum).choiceText{c});
        catch err
            set(getfield(handles,pushField),'String','');
        end
    end
    
end

% --- Executes on button press in pushbutton_3.
function pushbutton_3_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global story
pageNum = story.pageNum;

if length(story.page(pageNum).choiceTarget)>= 3;
    
    pageNum = story.page(pageNum).choiceTarget(3);
    story.pageNum = pageNum;
    story.path = cat(1,story.path,pageNum);
    set(handles.pageText_text,'String',story.page(pageNum).text);
    set(handles.pageNum_text,'String',num2str(pageNum))
    
    for c = 1:4
        pushField = sprintf('pushbutton_%d',c);
        try
            set(getfield(handles,pushField),'String',story.page(pageNum).choiceText{c});
        catch err
            set(getfield(handles,pushField),'String','');
        end
        
    end
    
end


% --- Executes on button press in pushbutton_4.
function pushbutton_4_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton_4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global story
pageNum = story.pageNum;

if length(story.page(pageNum).choiceTarget)>= 4;
    
    pageNum = story.page(pageNum).choiceTarget(4);
    story.pageNum = pageNum;
    story.path = cat(1,story.path,pageNum);
    set(handles.pageText_text,'String',story.page(pageNum).text);
    set(handles.pageNum_text,'String',num2str(pageNum))
    
    for c = 1:4
        pushField = sprintf('pushbutton_%d',c); try
            set(getfield(handles,pushField),'String',story.page(pageNum).choiceText{c});
        catch err
            set(getfield(handles,pushField),'String','');
        end
    end
    
end

% --- Executes on button press in back_pushbutton.
function back_pushbutton_Callback(hObject, eventdata, handles)
% hObject    handle to back_pushbutton (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global story

if length(story.path)>1
    story.path = story.path(1:end-1);
    story.pageNum = story.path(end);
    
    pageNum = story.pageNum;
    set(handles.pageText_text,'String',story.page(pageNum).text);
    set(handles.pageNum_text,'String',num2str(pageNum))
    
    for c = 1:4
        pushField = sprintf('pushbutton_%d',c);
        try
            set(getfield(handles,pushField),'String',story.page(pageNum).choiceText{c});
        catch err
            set(getfield(handles,pushField),'String','');
        end
    end
    
end



% --- Executes on button press in StartStory_pushbutton.
function StartStory_pushbutton_Callback(hObject, eventdata, handles)
% hObject    handle to StartStory_pushbutton (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

story = demoStory;
global story
story.pageNum = 1;
story.path = 1;
set(handles.pageText_text,'String',story.page(1).text);
set(handles.pageNum_text,'String','1')

for c = 1:length(story.page(1).choiceText)
    pushField = sprintf('pushbutton_%d',c);
    set(getfield(handles,pushField),'String',story.page(1).choiceText{c});
end
