import 'dart:io';

void main() async {
  print('====================================================');
  print('🚀 Agente Profesional para Subir a GitHub 🚀');
  print('====================================================\n');

  // 1. Pedir el enlace del repositorio
  stdout.write('🔗 1. Introduce el enlace (URL) del nuevo repositorio de GitHub:\n> ');
  String? repoUrl = stdin.readLineSync();
  
  if (repoUrl == null || repoUrl.trim().isEmpty) {
    print('❌ Error: El enlace del repositorio es obligatorio. Cancelando.');
    return;
  }

  // 2. Pedir el mensaje del commit
  stdout.write('\n📝 2. Introduce el mensaje del commit (ej. "Primer commit"):\n> ');
  String? commitMessage = stdin.readLineSync();
  
  if (commitMessage == null || commitMessage.trim().isEmpty) {
    commitMessage = "Commit automático";
    print('⚠️ No se introdujo mensaje. Se usará el mensaje por defecto: "$commitMessage"');
  }

  // 3. Pedir el nombre de la rama o establecer 'main' por default
  stdout.write('\n🌿 3. Introduce el nombre de la rama (presiona Enter para usar "main" por defecto):\n> ');
  String? branchName = stdin.readLineSync();
  
  if (branchName == null || branchName.trim().isEmpty) {
    branchName = "main";
  }

  print('\n🔄 Iniciando proceso para enviar a GitHub...\n');

  // Función auxiliar para ejecutar comandos y mostrar su salida
  Future<void> runCommand(String command, List<String> args) async {
    print('▶️ Ejecutando: $command ${args.join(' ')}');
    var result = await Process.run(command, args, runInShell: true);
    
    if (result.stdout.toString().trim().isNotEmpty) {
      print(result.stdout);
    }
    if (result.stderr.toString().trim().isNotEmpty) {
      print(result.stderr);
    }
    if (result.exitCode != 0) {
      print('❌ El comando finalizó con código de salida: ${result.exitCode}');
    }
  }

  try {
    // 1. Inicializar repositorio git si no está inicializado
    var gitStatus = await Process.run('git', ['status'], runInShell: true);
    if (gitStatus.exitCode != 0) {
      print('📦 Inicializando repositorio Git local...');
      await runCommand('git', ['init']);
    }

    // 2. Agregar los archivos (git add .)
    await runCommand('git', ['add', '.']);
    
    // 3. Crear el commit
    await runCommand('git', ['commit', '-m', commitMessage]);
    
    // 4. Cambiar / establecer el nombre de la rama principal
    await runCommand('git', ['branch', '-M', branchName]);
    
    // 5. Configurar el origen remoto
    var checkRemote = await Process.run('git', ['remote', 'get-url', 'origin'], runInShell: true);
    if (checkRemote.exitCode == 0) {
      // Si el remoto origin ya existe, actualizamos la URL
      await runCommand('git', ['remote', 'set-url', 'origin', repoUrl.trim()]);
    } else {
      // Si no existe, lo agregamos
      await runCommand('git', ['remote', 'add', 'origin', repoUrl.trim()]);
    }
    
    // 6. Subir a GitHub
    print('🚀 Empujando cambios a GitHub...');
    await runCommand('git', ['push', '-u', 'origin', branchName]);
    
    print('\n✅ ¡Operación completada de forma profesional! El repositorio ha sido enviado a GitHub exitosamente.');
  } catch (e) {
    print('\n❌ Ocurrió un error inesperado durante la ejecución:');
    print(e);
  }
}
