package usuarios;

import com.intuit.karate.junit5.Karate;

class UsuariosRunner {
    @Karate.Test
    Karate rodar() {
        return Karate.run("usuarios").relativeTo(getClass());
    }
}
