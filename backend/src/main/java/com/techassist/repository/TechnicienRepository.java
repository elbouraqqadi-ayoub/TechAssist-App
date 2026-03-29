package com.techassist.repository;

import com.techassist.model.Technicien;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface TechnicienRepository extends JpaRepository<Technicien, UUID> {
    List<Technicien> findByDisponibleTrue();

    @Query("SELECT t FROM Technicien t WHERE t.disponible = true AND :specialite = ANY(t.specialites)")
    List<Technicien> findByDisponibleTrueAndSpecialite(String specialite);
}
