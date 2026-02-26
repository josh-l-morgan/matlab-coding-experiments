function varargout = RollGui(varargin)
% ROLLGUI MATLAB code for RollGui.fig
%      ROLLGUI, by itself, creates a new ROLLGUI or raises the existing
%      singleton*.
%
%      H = ROLLGUI returns the handle to a new ROLLGUI or the handle to
%      the existing singleton*.
%
%      ROLLGUI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in ROLLGUI.M with the given input arguments.
%
%      ROLLGUI('Property','Value',...) creates a new ROLLGUI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before RollGui_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to RollGui_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help RollGui

% Last Modified by GUIDE v2.5 24-Mar-2013 16:52:31

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @RollGui_OpeningFcn, ...
                   'gui_OutputFcn',  @RollGui_OutputFcn, ...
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


% --- Executes just before RollGui is made visible.
function RollGui_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to RollGui (see VARARGIN)

% Choose default command line output for RollGui
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes RollGui wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = RollGui_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in Roll_pushbutton.
function Roll_pushbutton_Callback(hObject, eventdata, handles)
% hObject    handle to Roll_pushbutton (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
diceNum = str2num(get(handles.DiceNum_edit,'String'));

randNums = fix(rand(1,diceNum)*20)+1;

randStr  = num2str(randNums)

set(handles.results,'String',randStr);


function DiceNum_edit_Callback(hObject, eventdata, handles)
% hObject    handle to DiceNum_edit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of DiceNum_edit as text
%        str2double(get(hObject,'String')) returns contents of DiceNum_edit as a double


% --- Executes during object creation, after setting all properties.
function DiceNum_edit_CreateFcn(hObject, eventdata, handles)
% hObject    handle to DiceNum_edit (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

set(hObject,'String','1')


function results_Callback(hObject, eventdata, handles)
% hObject    handle to results (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of results as text
%        str2double(get(hObject,'String')) returns contents of results as a double


% --- Executes during object creation, after setting all properties.
function results_CreateFcn(hObject, eventdata, handles)
% hObject    handle to results (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
