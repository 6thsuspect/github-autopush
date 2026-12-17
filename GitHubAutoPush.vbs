Option Explicit

Dim shell, fso
Dim projectPath, repoURL, branchName
Dim commitMessage, gitName, gitEmail
Dim result, headExists, diffCode, tempFile, msgFile, remoteExists
Dim remoteOut, remoteHeadsExist, syncExitCode, forcePush, pushArgs

Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

' ==========================================
' DEFAULT GITHUB CONFIGURATION
' ==========================================

gitName = "Git Username"
gitEmail = "Git Email"

' ==========================================
' 1. CHECK GIT INSTALLATION
' ==========================================

If RunGitQuiet("--version") <> 0 Then
    MsgBox "Git is not installed or not available in PATH." & vbCrLf & _
           "Install Git for Windows first.", _
           vbCritical, "GitHub Auto Push"
    WScript.Quit
End If

' ==========================================
' 2. PROJECT FOLDER INPUT
' ==========================================

projectPath = InputBox( _
    "Paste your local project folder path:" & vbCrLf & vbCrLf & _
    "Example: D:\Projects\Animal-sound", _
    "GitHub Auto Push - Project Folder", _
    shell.CurrentDirectory)

projectPath = Trim(projectPath)

If projectPath = "" Then WScript.Quit

If Not fso.FolderExists(projectPath) Then
    MsgBox "Project folder does not exist!", vbCritical
    WScript.Quit
End If

shell.CurrentDirectory = projectPath

' ==========================================
' 3. GITHUB REPOSITORY URL INPUT
' ==========================================

repoURL = InputBox( _
    "Paste your GitHub repository URL:" & vbCrLf & vbCrLf & _
    "Example:" & vbCrLf & _
    "https://github.com/6thsuspect/Animal-sound.git", _
    "GitHub Repository URL")

repoURL = Trim(repoURL)

If repoURL = "" Then WScript.Quit

If InStr(1, repoURL, "github.com/", vbTextCompare) = 0 _
Or InStr(repoURL, """") > 0 _
Or InStr(repoURL, " ") > 0 _
Or InStr(repoURL, "&") > 0 _
Or InStr(repoURL, "|") > 0 Then

    MsgBox "Invalid GitHub repository URL!", vbCritical
    WScript.Quit

End If

' ==========================================
' 4. BRANCH NAME INPUT
' ==========================================

branchName = InputBox( _
    "Enter GitHub branch name:", _
    "Branch Name", "main")

branchName = Trim(branchName)

If branchName = "" Then WScript.Quit

If InStr(branchName, """") > 0 _
Or InStr(branchName, " ") > 0 _
Or InStr(branchName, "&") > 0 _
Or InStr(branchName, "|") > 0 Then

    MsgBox "Invalid branch name!", vbCritical
    WScript.Quit

End If

' ==========================================
' 5. COMMIT MESSAGE INPUT
' ==========================================

commitMessage = InputBox( _
    "Enter commit message:", _
    "Commit Message", _
    "Updated project")

commitMessage = Trim(commitMessage)

If commitMessage = "" Then WScript.Quit

If InStr(commitMessage, """") > 0 Then
    MsgBox "Double quotes are not allowed in commit message.", vbCritical
    WScript.Quit
End If

' ==========================================
' 5A. GIT USERNAME INPUT
' ==========================================

gitName = InputBox( _
    "Enter Git username:", _
    "Git Username", _
    gitName)

gitName = Trim(gitName)

If gitName = "" Then WScript.Quit

If InStr(gitName, """") > 0 Then
    MsgBox "Double quotes are not allowed in Git username.", vbCritical
    WScript.Quit
End If

' ==========================================
' 5B. GIT EMAIL INPUT
' ==========================================

gitEmail = InputBox( _
    "Enter Git email:", _
    "Git Email", _
    gitEmail)

gitEmail = Trim(gitEmail)

If gitEmail = "" Then WScript.Quit

If InStr(gitEmail, """") > 0 _
Or InStr(gitEmail, " ") > 0 _
Or InStr(gitEmail, "@") = 0 Then

    MsgBox "Invalid Git email!", vbCritical
    WScript.Quit

End If

' ==========================================
' 6. CONFIRMATION
' ==========================================

result = MsgBox( _
    "PLEASE CONFIRM YOUR GITHUB DETAILS" & vbCrLf & vbCrLf & _
    "Project Folder:" & vbCrLf & projectPath & vbCrLf & vbCrLf & _
    "Repository:" & vbCrLf & repoURL & vbCrLf & vbCrLf & _
    "Branch: " & branchName & vbCrLf & _
    "Commit: " & commitMessage & vbCrLf & vbCrLf & _
    "Git Username: " & gitName & vbCrLf & _
    "Git Email: " & gitEmail & vbCrLf & vbCrLf & _
    "Proceed with GitHub push?", _
    vbYesNo + vbQuestion, "Confirm GitHub Push")

If result <> vbYes Then WScript.Quit

' ==========================================
' 7. INITIALIZE GIT REPOSITORY
' ==========================================

If Not RunGit("init") Then StopScript

' ==========================================
' 8. CONFIGURE GIT USER
' ==========================================

If Not RunGit("config user.name """ & gitName & """") Then StopScript
If Not RunGit("config user.email """ & gitEmail & """") Then StopScript

' ==========================================
' 9. ADD ALL PROJECT FILES
' ==========================================

If Not RunGit("add .") Then StopScript

' ==========================================
' 10. CHECK FOR CHANGES / COMMITS
' ==========================================

headExists = (RunGitQuiet("rev-parse --verify HEAD") = 0)
diffCode = RunGitQuiet("diff --cached --quiet")

If diffCode = 1 Then

    ' Changes available - create commit using a temp message file.
    tempFile = fso.BuildPath(fso.GetSpecialFolder(2).Path, fso.GetTempName())

    Set msgFile = fso.CreateTextFile(tempFile, True)
    msgFile.WriteLine commitMessage
    msgFile.Close

    If Not RunGit("commit -F """ & tempFile & """") Then
        On Error Resume Next
        fso.DeleteFile tempFile, True
        On Error GoTo 0
        StopScript
    End If

    On Error Resume Next
    fso.DeleteFile tempFile, True
    On Error GoTo 0

ElseIf diffCode = 0 Then

    If Not headExists Then
        MsgBox "No files are staged and the repository has no commits." & vbCrLf & _
               "Add at least one file to the project folder, then run again.", _
               vbCritical, "GitHub Auto Push"
        WScript.Quit
    End If

    MsgBox "No new changes detected." & vbCrLf & _
           "Continuing with existing commits.", _
           vbInformation, "GitHub Auto Push"

Else

    MsgBox "Unable to check staged changes.", vbCritical
    WScript.Quit

End If

' ==========================================
' 11. CONFIGURE GITHUB REMOTE
' ==========================================

remoteExists = (RunGitQuiet("remote get-url origin") = 0)

If remoteExists Then
    If Not RunGit("remote set-url origin """ & repoURL & """") Then StopScript
Else
    If Not RunGit("remote add origin """ & repoURL & """") Then StopScript
End If

' ==========================================
' 12. SET BRANCH NAME
' ==========================================

If Not RunGit("branch -M " & branchName) Then StopScript

' ==========================================
' 13. SYNC REMOTE BRANCH (AUTO-RESOLVE FETCH FIRST)
' ==========================================

forcePush = False

' Check if the branch already exists on the remote repository
syncExitCode = RunGitCapture("ls-remote --heads origin " & branchName, remoteOut)

If syncExitCode <> 0 Then
    MsgBox "Could not reach GitHub repository!" & vbCrLf & vbCrLf & _
           "Git Output:" & vbCrLf & remoteOut, _
           vbCritical, "GitHub Remote Error"
    WScript.Quit
End If

' Normalize line endings and check exact branch ref
remoteHeadsExist = (InStr(1, Replace(remoteOut, vbCr, "") & vbLf, _
                    "refs/heads/" & branchName & vbLf, vbTextCompare) > 0)

If remoteHeadsExist Then

    ' Remote already has commits/files (e.g. README.md) not present locally.
    ' Fetch and merge unrelated histories, favoring local files on conflict.
    If Not RunGit("fetch origin " & branchName) Then StopScript

    syncExitCode = RunGitQuiet("merge --allow-unrelated-histories --no-edit -X ours FETCH_HEAD")

    If syncExitCode <> 0 Then

        ' Abort failed merge and offer force push fallback
        RunGitQuiet("merge --abort")

        result = MsgBox( _
            "The remote repository has conflicting files that could not be merged automatically." & vbCrLf & vbCrLf & _
            "Do you want to FORCE PUSH and overwrite the remote repository with your local project?" & vbCrLf & vbCrLf & _
            "Yes = Force Push (overwrite remote)" & vbCrLf & _
            "No  = Cancel and resolve manually", _
            vbYesNo + vbExclamation, "Remote Conflict")

        If result = vbYes Then
            forcePush = True
        Else
            WScript.Quit
        End If

    End If

End If

' ==========================================
' 14. PUSH TO GITHUB (INTERACTIVE)
' ==========================================

result = MsgBox( _
    "Ready to upload project to GitHub." & vbCrLf & vbCrLf & _
    "A terminal window will open for the push." & vbCrLf & _
    "If GitHub asks for authentication:" & vbCrLf & _
    "- Sign in via the browser/credential popup, OR" & vbCrLf & _
    "- Enter your GitHub username and a Personal Access Token (PAT) as the password." & vbCrLf & vbCrLf & _
    "Do NOT close the terminal window while pushing." & vbCrLf & vbCrLf & _
    "Click OK to start push.", _
    vbOKCancel + vbInformation, "GitHub Upload")

If result <> vbOK Then WScript.Quit

If forcePush Then
    pushArgs = "push --force -u origin " & branchName
Else
    pushArgs = "push -u origin " & branchName
End If

If Not RunGitInteractive(pushArgs) Then
    WScript.Quit
End If

' ==========================================
' 15. SUCCESS MESSAGE
' ==========================================

MsgBox "PROJECT SUCCESSFULLY PUSHED TO GITHUB!" & vbCrLf & vbCrLf & _
       "Repository: " & repoURL & vbCrLf & _
       "Branch: " & branchName & vbCrLf & _
       "Git User: " & gitName & vbCrLf & _
       "Git Email: " & gitEmail & vbCrLf & vbCrLf & _
       "Your project is now updated on GitHub.", _
       vbInformation, "GitHub Auto Push - Success"

WScript.Quit

' ==========================================
' GIT COMMAND EXECUTION FUNCTIONS
' ==========================================

Function RunGit(arguments)
    Dim cmd, exitCode, logFile, logText

    logFile = fso.BuildPath(fso.GetSpecialFolder(2).Path, fso.GetTempName())
    cmd = "cmd.exe /c git " & arguments & " > """ & logFile & """ 2>&1"

    On Error Resume Next
    exitCode = shell.Run(cmd, 0, True)

    If Err.Number <> 0 Then
        MsgBox "Git command could not start:" & vbCrLf & vbCrLf & _
               "git " & arguments, _
               vbCritical, "Git Error"
        Err.Clear
        RunGit = False
        Exit Function
    End If
    On Error GoTo 0

    If exitCode = 0 Then
        RunGit = True
    Else
        logText = Trim(ReadTextFile(logFile))
        If logText = "" Then logText = "(No output captured)"

        MsgBox "Git command failed:" & vbCrLf & vbCrLf & _
               "git " & arguments & vbCrLf & vbCrLf & _
               "Exit Code: " & exitCode & vbCrLf & vbCrLf & _
               "Git Output:" & vbCrLf & logText, _
               vbCritical, "Git Error"
        RunGit = False
    End If

    On Error Resume Next
    If fso.FileExists(logFile) Then fso.DeleteFile logFile, True
    On Error GoTo 0
End Function

Function RunGitQuiet(arguments)
    Dim cmd, exitCode, logFile

    logFile = fso.BuildPath(fso.GetSpecialFolder(2).Path, fso.GetTempName())
    cmd = "cmd.exe /c git " & arguments & " > """ & logFile & """ 2>&1"

    On Error Resume Next
    exitCode = shell.Run(cmd, 0, True)

    If Err.Number <> 0 Then
        exitCode = -1
        Err.Clear
    End If
    On Error GoTo 0

    On Error Resume Next
    If fso.FileExists(logFile) Then fso.DeleteFile logFile, True
    On Error GoTo 0

    RunGitQuiet = exitCode
End Function

Function RunGitCapture(arguments, ByRef outputText)
    Dim cmd, exitCode, logFile, logText

    logFile = fso.BuildPath(fso.GetSpecialFolder(2).Path, fso.GetTempName())
    cmd = "cmd.exe /c git " & arguments & " > """ & logFile & """ 2>&1"

    On Error Resume Next
    exitCode = shell.Run(cmd, 0, True)

    If Err.Number <> 0 Then
        exitCode = -1
        Err.Clear
    End If
    On Error GoTo 0

    logText = ReadTextFile(logFile)
    outputText = Trim(logText)

    On Error Resume Next
    If fso.FileExists(logFile) Then fso.DeleteFile logFile, True
    On Error GoTo 0

    RunGitCapture = exitCode
End Function

Function RunGitInteractive(arguments)
    Dim cmd, exitCode

    ' Visible console window.
    ' Pauses on failure so the user can read the exact Git message,
    ' then exits with Git's original exit code.
    cmd = "cmd.exe /v:on /c ""git " & arguments & " & set ec=!errorlevel! & if !ec! neq 0 pause & exit /b !ec!"""

    On Error Resume Next
    exitCode = shell.Run(cmd, 1, True)

    If Err.Number <> 0 Then
        MsgBox "Git command could not start:" & vbCrLf & vbCrLf & _
               "git " & arguments, _
               vbCritical, "Git Error"
        Err.Clear
        RunGitInteractive = False
        Exit Function
    End If
    On Error GoTo 0

    If exitCode = 0 Then
        RunGitInteractive = True
    ElseIf exitCode = -1073741510 Then
        MsgBox "Git command was interrupted (terminal closed or Ctrl+C)." & vbCrLf & vbCrLf & _
               "Please keep the terminal window open while pushing.", _
               vbCritical, "Git Interrupted"
        RunGitInteractive = False
    Else
        MsgBox "GITHUB PUSH FAILED!" & vbCrLf & vbCrLf & _
               "Git Exit Code: " & exitCode & vbCrLf & vbCrLf & _
               "Please read the error message shown in the terminal window." & vbCrLf & vbCrLf & _
               "Common causes and fixes:" & vbCrLf & _
               "1. Authentication failed:" & vbCrLf & _
               "   Use a GitHub Personal Access Token (PAT) as password," & vbCrLf & _
               "   or sign in through the browser/credential popup." & vbCrLf & _
               "2. Remote has existing files (e.g. README):" & vbCrLf & _
               "   The script normally auto-merges this. If it still fails," & vbCrLf & _
               "   run 'git pull origin " & branchName & " --allow-unrelated-histories'" & vbCrLf & _
               "   in the folder, resolve conflicts, then run this script again." & vbCrLf & _
               "3. Repository URL is wrong or you lack write permission.", _
               vbCritical, "GitHub Push Failed"
        RunGitInteractive = False
    End If
End Function

Function ReadTextFile(filePath)
    Dim f, content
    content = ""
    On Error Resume Next
    If fso.FileExists(filePath) Then
        Set f = fso.OpenTextFile(filePath, 1)
        If Not f.AtEndOfStream Then
            content = f.ReadAll
        End If
        f.Close
    End If
    On Error GoTo 0
    ReadTextFile = content
End Function

Sub StopScript()
    WScript.Quit
End Sub