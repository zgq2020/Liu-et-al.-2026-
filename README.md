# Liu-et-al.-2026-
## Code used in Liu et al. (2026). This script modified from Chandel et al. (2024), to automatically evaluate shadow-induced escape responses.
From https://github.com/Craig-Montell-Lab/Chandel_DeBeaubien_2023. 
Chandel, A., Debeaubien, N. A., Ganguly, A., Meyerhof, G. T., Krumholz, A. A., Liu, J., et al. （2024）. Thermal infrared directs host-seeking behaviour in Aedes aegypti mosquitoes. Nature, 633, 615-623.
___
Usage Steps:
### 1.Open the Launch_tracker.m script.
Replace the content within single quotes in YourPath = 'YourPath' with the directory where your script is located (line 4).

### 2.Place the '.mov' or '.mp4' video files in a folder named v.
You can modify the code fileList = dir('*.mp4') to recognize different video types (line 25).

### 3.Run the Launch_tracker.m script, and a window will pop up for you to select the directory, and just click to 'select folder'.
The code will continue to run automatically, and a window will prompt you to select the zones.
The default configuration is to capture zone by selecting the zone vertices in clockwise fashion starting at the top left.

### 4.Generate the background model (ModeBackgroundModel2.m).
The code will continue to run, and a window will display the current background model. The command line window will prompt 'Do you want to modify the background model? (y/n):' to ask if you need to modify the background model.
If the generated background model meets your requirements, enter 'n' to skip the step of modifying the background model.
Conversely, if 'y' is entered, the background model will be modified.
Background model modification steps:
- Hold down the left mouse button and drag to select the area to be modified.
- When the mouse cursor is in the selected area of the box, it will become a cross. Double-click the left mouse button.
- In the MATLAB command line window, enter the time point (in seconds) to replace the video, and press Enter.
- MATLAB will display the modified background image. If you need to continue modifying, input 'y' and repeat the first three steps; otherwise, input 'n' to exit the background modification.

### 5.Run Analyze_data3.m, which can calculate the relevant parameters.
