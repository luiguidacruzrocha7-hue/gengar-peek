// Gengar Peek.exe: so abre bin\gengar-peek.ps1 (o launcher de verdade) sem janela de console.
// Compilado com:
// csc /target:winexe /win32icon:bin\assets\haunter-icon.ico /out:"Gengar Peek.exe" bin\assets\gengar-peek-exe.cs
using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

[assembly: System.Reflection.AssemblyTitle("Gengar Peek")]
[assembly: System.Reflection.AssemblyProduct("Gengar Peek")]
[assembly: System.Reflection.AssemblyDescription("Launcher roxo do StivenLVDK")]
[assembly: System.Reflection.AssemblyVersion("1.0.0.0")]
[assembly: System.Reflection.AssemblyFileVersion("1.0.0.0")]

static class GengarPeekLauncher {
    [STAThread]
    static int Main(string[] args) {
        string here = AppDomain.CurrentDomain.BaseDirectory;
        string script = Path.Combine(here, "bin", "gengar-peek.ps1");
        if (!File.Exists(script)) {
            MessageBox.Show("Nao achei bin\\gengar-peek.ps1 ao lado deste arquivo.", "Gengar Peek",
                MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
        string extra = "";
        foreach (string a in args) {
            extra += " \"" + a.Replace("\"", "") + "\"";
        }
        var psi = new ProcessStartInfo("powershell.exe",
            "-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + script + "\"" + extra);
        psi.WorkingDirectory = here;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        try {
            Process.Start(psi);
            return 0;
        } catch (Exception ex) {
            MessageBox.Show("Nao consegui abrir o launcher: " + ex.Message, "Gengar Peek",
                MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
