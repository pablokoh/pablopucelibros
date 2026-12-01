package com.puce.controller;

import com.puce.entity.Libro;
import com.puce.service.LibroService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;

@Controller
@RequestMapping("/libros")
public class LibroController {

    @Autowired
    private LibroService libroService;

    // Lista de libros
    @GetMapping("")
    public String listarLibros(@RequestParam(defaultValue = "") String inputLibro, Model model) {
        List<Libro> libros = libroService.buscarLibroTitulo(inputLibro);
        model.addAttribute("libros", libros);
        model.addAttribute("inputLibro", inputLibro);
        return "pages/libroLista";
    }

    // Mostrar el formulario
    @GetMapping("/nuevo")
    public String mostrarFormulario(Model model){
        Libro libro = new Libro();
        model.addAttribute("libro", libro);
        return "pages/libroForm";
    }

    // Enviar los datos a la bd
    @PostMapping("/registrarLibro")
    public String guardarLibro(@Valid Libro libro, BindingResult result){
      // no repetir titulos
        if (libroService.existeTitulo(libro.getTitulo(), libro.getId())) {
            result.rejectValue("titulo", "error.titulo", "Ya existe un libro con ese título");
        }

        if (result.hasErrors()) {
            return "pages/libroForm";
        }
        libroService.guardarLibro(libro);
        return "redirect:/libros";
    }

    //actualizar
    @GetMapping("/actualizarLibro/{id}")
    public String actualizarLibro(@PathVariable Long id, Model model){
        Optional<Libro> libro = libroService.buscarLibroById(id);

        model.addAttribute("libro", libro.orElse(new Libro()));
        return "pages/libroForm";
    }

    //eliminar
    @DeleteMapping("/eliminarLibro/{id}")
    public String eliminarLibro(@PathVariable Long id){
        libroService.eliminarLibro(id);
        return "redirect:/libros";
    }
}
