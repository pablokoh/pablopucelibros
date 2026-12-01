
package com.puce.service;

import com.puce.entity.Libro;
import com.puce.repository.LibroRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class LibroService {

    @Autowired
    private LibroRepository libroRepository;

    // Guardar libro
    public Libro guardarLibro(Libro libro) {
        libroRepository.save(libro);
        return libro;
    }

    // Listar todos los libros
    public List<Libro> listarLibros() {
        return libroRepository.findAll();
    }

    // Buscar libros por titulo
    public List<Libro> buscarLibroTitulo(String inputLibro) {
        return libroRepository.findByTituloContainingIgnoreCase(inputLibro);
    }

    // Eliminar libro por id (si no existe, no hace nada)
    public void eliminarLibro(Long id) {
        libroRepository.deleteById(id);
    }

    // Buscar libro por id
    public Optional<Libro> buscarLibroById(Long id) {
        return libroRepository.findById(id);
    }

    // ¿Existe otro libro con ese título? Al crear, idActual es null;
    // al actualizar, no se cuenta el propio libro.
    public boolean existeTitulo(String titulo, Long idActual) {
        if (idActual == null) {
            return libroRepository.existsByTituloIgnoreCase(titulo);
        }
        return libroRepository.existsByTituloIgnoreCaseAndIdNot(titulo, idActual);
    }
}

